import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// CPU-side controller for GPU ping-pong computation variables.
///
/// ```js
/// const gpu = new GPUComputationRenderer( 64, 64, renderer );
/// gpu.addVariable( 'pos', shader, gpu.createTexture() );
/// ```
///
/// ```swift
/// let gpu = GPUComputationRenderer(sizeX: 64, sizeY: 64, renderer: renderer)
/// let variable = gpu.addVariable("pos", shader, gpu.createTexture())
/// ```
@MainActor
public final class GPUComputationRenderer {
    /// A computation variable with ping-pong render targets.
    public final class Variable {
        public let name: String
        public var computeFragmentShader: String
        public var initialValueTexture: DataTexture?
        public var dependencies: [Variable] = []
        public var renderTargets: [MetalRenderTarget?] = [nil, nil]
        public var material: ShaderMaterial?
        public var wrapS: TextureWrapping = ClampToEdgeWrapping
        public var wrapT: TextureWrapping = ClampToEdgeWrapping
        public var minFilter: TextureFilter = NearestFilter
        public var magFilter: TextureFilter = NearestFilter
        public var needsUpdate = true

        public init(name: String, computeFragmentShader: String, initialValueTexture: DataTexture?) {
            self.name = name
            self.computeFragmentShader = computeFragmentShader
            self.initialValueTexture = initialValueTexture
        }
    }

    public let sizeX: Int
    public let sizeY: Int
    public let renderer: MetalRenderer
    public var variables: [Variable] = []
    public var currentTextureIndex = 0
    public var dataType: TextureDataType = FloatType
    public var error: String?

    public init(sizeX: Int, sizeY: Int, renderer: MetalRenderer) {
        self.sizeX = max(1, sizeX)
        self.sizeY = max(1, sizeY)
        self.renderer = renderer
    }

    public func setDataType(_ type: TextureDataType) {
        dataType = type
    }

    public func addVariable(
        _ variableName: String,
        _ computeFragmentShader: String,
        _ initialValueTexture: DataTexture?,
    ) -> Variable {
        let variable = Variable(
            name: variableName,
            computeFragmentShader: computeFragmentShader,
            initialValueTexture: initialValueTexture,
        )
        variable.material = createShaderMaterial(computeFragmentShader)
        variables.append(variable)
        return variable
    }

    public func setVariableDependencies(_ variable: Variable, _ dependencies: [Variable]) {
        variable.dependencies = dependencies
    }

    public func initialize() -> String? {
        for variable in variables {
            variable.renderTargets = [
                createRenderTarget(),
                createRenderTarget(),
            ]
            variable.material = createShaderMaterial(variable.computeFragmentShader)
        }
        currentTextureIndex = 0
        error = nil
        return nil
    }

    public func compute() {
        let next = currentTextureIndex == 0 ? 1 : 0
        for variable in variables where variable.needsUpdate {
            let target = variable.renderTargets[next]
            variable.material?.uniforms["resolution"] = Uniform(Vector2(CGFloat(sizeX), CGFloat(sizeY)))
            if let target {
                doRenderTarget(variable.material, target)
            }
        }
        currentTextureIndex = next
    }

    public func getCurrentRenderTarget(_ variable: Variable) -> MetalRenderTarget? {
        variable.renderTargets[currentTextureIndex]
    }

    public func getAlternateRenderTarget(_ variable: Variable) -> MetalRenderTarget? {
        variable.renderTargets[currentTextureIndex == 0 ? 1 : 0]
    }

    public func createShaderMaterial(_ fragmentShader: String) -> ShaderMaterial {
        let material = ShaderMaterial()
        material.name = "GPUComputationRenderer.material"
        material.fragmentShader = fragmentShader
        material.uniforms["resolution"] = Uniform(Vector2(CGFloat(sizeX), CGFloat(sizeY)))
        return material
    }

    public func createRenderTarget(
        wrapS: TextureWrapping = ClampToEdgeWrapping,
        wrapT: TextureWrapping = ClampToEdgeWrapping,
        minFilter: TextureFilter = NearestFilter,
        magFilter: TextureFilter = NearestFilter,
    ) -> MetalRenderTarget? {
        try? MetalRenderTarget(width: sizeX, height: sizeY)
    }

    public func createTexture() -> DataTexture {
        let count = sizeX * sizeY * 4
        let array = TypedArray(kind: .float32, length: count)
        let texture = DataTexture(array, sizeX, sizeY, RGBAFormat, dataType)
        texture.needsUpdate = true
        return texture
    }

    public func renderTexture(_ input: Texture?, _ output: MetalRenderTarget?) {
        guard let output else { return }
        doRenderTarget(createShaderMaterial(""), output)
    }

    public func doRenderTarget(_ material: ShaderMaterial?, _ output: MetalRenderTarget) {
        let previous = renderer.renderTarget
        renderer.setRenderTarget(output)
        renderer.setRenderTarget(previous)
    }

    public func addResolutionDefine(_ shader: String) -> String {
        "define resolution vec2(\(sizeX).0, \(sizeY).0)\n" + shader
    }

    public func dispose() {
        for variable in variables {
            for target in variable.renderTargets {
                target?.texture.dispose()
            }
            variable.material?.dispose()
            variable.initialValueTexture?.dispose()
            variable.dependencies.removeAll()
        }
        variables.removeAll()
        currentTextureIndex = 0
        error = nil
    }
}
