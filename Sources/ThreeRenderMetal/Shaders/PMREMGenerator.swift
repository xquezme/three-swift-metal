import CoreGraphics
import Foundation
import Metal
import ThreeMacros
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Generates prefiltered mipmapped radiance environment maps for image-based lighting.
///
/// The generator converts an equirectangular texture, cubemap, or captured scene into a
/// `MetalCubeRenderTarget` whose mip levels store GGX-filtered radiance from a mirror at level
/// zero to roughness one. Sharp levels use GGX visible-normal sampling and the roughest levels
/// integrate a reduced source cubemap, matching the Three.js filtering strategy.
///
/// ```js
/// const pmremGenerator = new THREE.PMREMGenerator( renderer );
/// const envMap = pmremGenerator.fromEquirectangular( equirectTexture ).texture;
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let pmremGenerator = PMREMGenerator(renderer: renderer)
/// let envMap = try pmremGenerator.fromEquirectangular(equirectTexture).texture
/// scene.environment = envMap
/// ```
@MainActor
public final class PMREMGenerator {
    /// Options for `fromScene(_:sigma:near:far:options:)`.
    ///
    /// ```js
    /// const options = { size: 256, position: new THREE.Vector3( 0, 1, 0 ) };
    /// ```
    ///
    /// ```swift
    /// let options = PMREMGenerator.FromSceneOptions(size: 256, position: Vector3(0, 1, 0))
    /// ```
    @ThreeMemberwiseInit
    public struct FromSceneOptions: Sendable {
        /// The requested PMREM face size; rounded down to a power of two and at least 256.
        @ThreeInit(default: 256)
        public var size: Int

        /// The position of the internal cube camera that captures the scene.
        @ThreeInit(default: Vector3(0, 0, 0))
        public var position: Vector3
    }

    private let renderer: MetalRenderer
    private let processor: PMREMProcessor

    /// Creates a PMREM generator attached to a Metal renderer.
    public init(renderer: MetalRenderer) {
        self.renderer = renderer
        self.processor = PMREMProcessor(
            context: renderer.context,
            pipelineCache: renderer.pipelineCache,
            textureUploader: renderer.sceneRenderer.textureUploader,
        )
    }

    /// Generates a PMREM from an LDR or HDR equirectangular texture.
    ///
    /// The cube face size is one quarter of the image width, rounded down to a power of two
    /// and at least 256.
    ///
    /// ```js
    /// const pmremTarget = pmremGenerator.fromEquirectangular( hdrTexture );
    /// const envMap = pmremTarget.texture;
    /// ```
    ///
    /// ```swift
    /// let pmremTarget = try pmremGenerator.fromEquirectangular(hdrTexture)
    /// let envMap = pmremTarget.texture
    /// ```
    public func fromEquirectangular(
        _ equirectangular: Texture,
        renderTarget: MetalCubeRenderTarget? = nil,
    ) throws -> MetalCubeRenderTarget {
        try processor.fromEquirectangular(equirectangular, renderTarget: renderTarget)
    }

    /// Generates a PMREM from an LDR or HDR cube texture.
    ///
    /// The cube face size matches the input face size, rounded down to a power of two and at
    /// least 256.
    ///
    /// ```js
    /// const pmremTarget = pmremGenerator.fromCubemap( cubeTexture );
    /// const envMap = pmremTarget.texture;
    /// ```
    ///
    /// ```swift
    /// let pmremTarget = try pmremGenerator.fromCubemap(cubeTexture)
    /// let envMap = pmremTarget.texture
    /// ```
    public func fromCubemap(
        _ cubemap: Texture,
        renderTarget: MetalCubeRenderTarget? = nil,
    ) throws -> MetalCubeRenderTarget {
        try processor.fromCubemap(cubemap, renderTarget: renderTarget)
    }

    /// Captures a scene from six directions into a PMREM, optionally applying a Gaussian blur.
    ///
    /// - Parameters:
    ///   - scene: The scene to capture.
    ///   - sigma: The blur radius in radians before GGX prefiltering.
    ///   - near: The near plane distance of the internal cube camera.
    ///   - far: The far plane distance of the internal cube camera.
    ///   - options: The target face size and capture position.
    ///
    /// ```js
    /// const pmremTarget = pmremGenerator.fromScene( envScene, 0.04, 0.1, 100 );
    /// ```
    ///
    /// ```swift
    /// let pmremTarget = try pmremGenerator.fromScene(envScene, sigma: 0.04, near: 0.1, far: 100)
    /// ```
    public func fromScene(
        _ scene: Scene,
        sigma: CGFloat = 0,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        options: FromSceneOptions = FromSceneOptions(),
    ) throws -> MetalCubeRenderTarget {
        let size = PMREMProcessor.roundedSize(options.size)
        let target = try processor.makeTarget(size: size)
        let (sourceCube, sourceSize) = try processor.prepareSourceCube(size: size)
        let faceTarget = try MetalRenderTarget(
            device: renderer.context.device,
            width: sourceSize,
            height: sourceSize,
            pixelFormat: .rgba16Float,
            depthFormat: .depth32Float,
        )

        let cubeCamera = CubeCamera(near, far, nil)
        cubeCamera.coordinateSystem = WebGLCoordinateSystem
        cubeCamera.updateCoordinateSystem()
        cubeCamera.position.copy(options.position)
        cubeCamera.updateMatrixWorld()
        let cameras = cubeCamera.children.compactMap { $0 as? PerspectiveCamera }
        guard cameras.count == 6 else {
            throw MetalRenderError.invalidRenderTarget("fromScene requires six cube face cameras")
        }
        guard let faceTexture = faceTarget.colorTexture else {
            throw MetalRenderError.textureCreation
        }
        for (face, camera) in cameras.enumerated() {
            try renderer.sceneRenderer.render(
                scene: scene,
                camera: camera,
                canvas: renderer.canvas,
                target: faceTarget,
                parameters: renderer.parameters,
                clearColor: renderer.clearColor,
                clearAlpha: CGFloat(renderer.clearAlpha),
                shadowMap: renderer.shadowMap,
                toneMapping: .noToneMapping,
                toneMappingExposure: 1,
                linearOutput: true,
            )
            try processor.copyFace(
                from: faceTexture,
                toCube: sourceCube,
                face: face,
                size: sourceSize,
            )
        }
        try processor.generateSourceMipmaps(size: sourceSize)
        try processor.applyPMREM(to: target, sigma: CGFloat(sigma))
        return target
    }

    /// Pre-compiles the equirectangular conversion shader.
    public func compileEquirectangularShader() {
        processor.compileEquirectangularShader()
    }

    /// Pre-compiles the cubemap conversion shader.
    public func compileCubemapShader() {
        processor.compileCubemapShader()
    }

    /// Returns the roughness a PMREM mip level has been prefiltered for.
    public static func lodToRoughness(lod: CGFloat, maxLod: CGFloat) -> CGFloat {
        PMREMProcessor.lodToRoughness(lod: lod, maxLod: maxLod)
    }

    /// Releases the generator's internal source resources and compiled shader state.
    ///
    /// Targets returned by the generator belong to the caller and are not disposed.
    public func dispose() {
        processor.dispose()
    }
}
