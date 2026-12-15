import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Displays a shadow map as a screen-space HUD panel.
///
/// ```js
/// const viewer = new ShadowMapViewer( light );
/// viewer.update();
/// ```
///
/// ```swift
/// let viewer = ShadowMapViewer(light: light)
/// viewer.update(viewportWidth: 1024, viewportHeight: 768)
/// ```
@MainActor
public final class ShadowMapViewer {
    /// The viewer panel size in points.
    public typealias Size = CGSize

    /// The viewer panel origin in points.
    public typealias Position = CGPoint

    public let light: Light
    public var enabled = true
    public var size = CGSize(width: 256, height: 256)
    public var position = CGPoint(x: 10, y: 10)
    public let scene = Scene()
    public let camera: OrthographicCamera
    public let mesh: Mesh
    public let material: ShaderMaterial
    public var viewportWidth: CGFloat
    public var viewportHeight: CGFloat

    public init(light: Light, viewportWidth: CGFloat = 1024, viewportHeight: CGFloat = 768) {
        self.light = light
        self.viewportWidth = viewportWidth
        self.viewportHeight = viewportHeight
        camera = OrthographicCamera(
            CGFloat(-viewportWidth / 2),
            CGFloat(viewportWidth / 2),
            CGFloat(viewportHeight / 2),
            CGFloat(-viewportHeight / 2),
            1,
            10,
        )
        camera.position.set(0, 0, 2)
        material = ShaderMaterial(
            parameters: .init(
                name: "ShadowMapViewer",
                uniforms: [
                    "tDiffuse": Uniform(Texture()),
                    "opacity": Uniform(CGFloat(1)),
                    "reversedDepth": Uniform(CGFloat(0)),
                ],
                vertexShader: Self.vertexShader,
                fragmentShader: Self.fragmentShader,
            )
        )
        let geometry = PlaneGeometry(CGFloat(size.width), CGFloat(size.height))
        mesh = Mesh(geometry, material)
        scene.add(mesh)
        update()
    }

    public func setSize(width: CGFloat, height: CGFloat) {
        size = CGSize(width: width, height: height)
        mesh.scale.set(CGFloat(width) / 256, CGFloat(height) / 256, 1)
        update()
    }

    public func setPosition(x: CGFloat, y: CGFloat) {
        position = CGPoint(x: x, y: y)
        update()
    }

    public func update() {
        let width = CGFloat(size.width)
        let height = CGFloat(size.height)
        mesh.scale.set(width / 256, height / 256, 1)
        mesh.position.set(
            CGFloat(-viewportWidth / 2) + width / 2 + CGFloat(position.x),
            CGFloat(viewportHeight / 2) - height / 2 - CGFloat(position.y),
            0,
        )
        camera.left = CGFloat(-viewportWidth / 2)
        camera.right = CGFloat(viewportWidth / 2)
        camera.top = CGFloat(viewportHeight / 2)
        camera.bottom = CGFloat(-viewportHeight / 2)
        camera.updateProjectionMatrix()
        mesh.updateMatrixWorld(true)
    }

    public func updateForWindowResize(width: CGFloat, height: CGFloat) {
        viewportWidth = width
        viewportHeight = height
        update()
    }

    public func render(_ renderer: MetalRenderer) {
        guard enabled else { return }
        let shadow: LightShadow?
        if let directional = light as? DirectionalLight {
            shadow = directional.shadow
        } else if let spot = light as? SpotLight {
            shadow = spot.shadow
        } else {
            shadow = nil
        }
        guard let texture = shadow?.map?.texture else { return }
        material.uniforms["tDiffuse"]?.value = texture
        renderer.setRenderTarget(nil)
        renderer.clear(color: false, depth: true, stencil: false)
        renderer.render(scene, camera)
    }

    private static let vertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    private static let fragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float opacity;
        uniform float reversedDepth;
        varying vec2 vUv;
        void main() {
            float depth = texture2D(tDiffuse, vUv).r;
            float value = depth;
            if (reversedDepth < 0.5) {
                value = 1.0 - depth;
            }
            gl_FragColor = vec4(vec3(value), opacity);
        }
        """
}
