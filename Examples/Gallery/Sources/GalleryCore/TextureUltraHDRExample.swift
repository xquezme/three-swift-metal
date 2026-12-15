import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum TextureUltraHDRExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 50, aspect: 16.0 / 10.0, near: 1, far: 500)
            .position(x: 0, y: 0, z: -6)
        camera.lookAt(0, 0, 0)
        let material = Material.standard(roughness: controls.roughness, metalness: controls.metalness)
        let texture =
            try await HDRLoader().loadAsync(
                assetRoot.appendingPathComponent("textures/equirectangular/spruit_sunrise_1k.hdr").path
            ) as? DataTexture
        texture?.mapping = EquirectangularReflectionMapping
        let scene = Scene {
            Mesh(
                geometry: .torusKnot(radius: 1, tube: 0.4, tubularSegments: 128, radialSegments: 128, p: 1, q: 3),
                material: material,
            )
        }
        .background(texture)
        .environment(texture)
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.toneMapping = ACESFilmicToneMapping
                renderer.toneMappingExposure = controls.exposure
            },
            animate: { renderer, _ in
                material.roughness = controls.roughness
                material.metalness = controls.metalness
                renderer.toneMappingExposure = controls.exposure
            },
            cameraProfile: .init(
                target: Vector3(0, 0, 0),
                autoRotate: true,
                autoRotateSpeed: 0.2094395,
            ),
        )
    }
}
