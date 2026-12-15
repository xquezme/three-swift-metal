import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum AnimationKeyframesExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 40, aspect: 16.0 / 10.0, near: 1, far: 100)
            .position(x: 5, y: 2, z: 8)
        camera.lookAt(0, 0.7, 0)
        let sun = Object3D.directionalLight(color: 0xfff2d8, intensity: 3)
            .position(x: -0.8, y: 0.19, z: 0.56)
        sun.position.normalize()
        let gltf = try await GLTFLoader().loadAsync(assetRoot.appendingPathComponent("models/gltf/Horse.glb").path)
        let model = gltf.scene
            .position(x: 1, y: 0, z: 0)
            .scale(x: 0.02, y: 0.02, z: 0.02)
        let scene = Scene {
            Object3D.hemisphereLight(skyColor: 0xffffff, groundColor: 0x8d8d8d, intensity: 1.5)
            sun
            model
        }
        .background(Color(0x8fbfe8))
        let mixer = AnimationMixer(model)
        if let clip = gltf.animations.first {
            mixer.clipAction(clip).play()
        }
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.toneMapping = ACESFilmicToneMapping
            },
            animate: { renderer, time in
                renderer.toneMappingExposure = controls.exposure
                _ = mixer
                model.position.x = 1 + sin(CGFloat(time) * 1.2) * 0.35
                model.rotation.y = sin(CGFloat(time) * 0.8) * 0.25
            },
        )
    }
}
