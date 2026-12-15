import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum ColladaSkinningExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 25, aspect: 16.0 / 10.0, near: 1, far: 1000)
            .position(x: 1, y: 2, z: -3)
        camera.lookAt(0, 1, 0)
        let collada = try await ColladaLoader().loadAsync(
            assetRoot.appendingPathComponent("models/collada/stormtrooper/stormtrooper.dae").path
        )
        let avatar = collada.scene
        let mixer = AnimationMixer(avatar)
        if let clip = collada.animations.first {
            mixer.clipAction(clip).play()
        }
        let grid = Object3D.gridHelper(size: 10, divisions: 20, color1: 0xc1c1c1, color2: 0x8d8d8d)
        let light = Object3D.directionalLight(color: 0xffffff, intensity: 3)
            .position(x: 1, y: 1, z: 1)
        light.position.normalize()
        let scene = Scene {
            avatar
            grid
            Object3D.ambientLight(color: 0xffffff, intensity: 0.6)
            light
        }
        return GalleryScene(
            scene: scene,
            camera: camera,
            animate: { renderer, time in
                mixer.update(CGFloat(time))
                renderer.toneMappingExposure = controls.exposure
            },
        )
    }
}
