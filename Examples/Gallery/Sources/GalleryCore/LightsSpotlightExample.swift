import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum LightsSpotlightExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 40, aspect: 16.0 / 10.0, near: 0.1, far: 100)
            .position(x: 7, y: 4, z: 1)
        camera.lookAt(0, 1, 0)
        let map =
            try await TextureLoader().loadAsync(assetRoot.appendingPathComponent("textures/disturb.jpg").path)
            as? Texture
        map?.colorSpace = SRGBColorSpace
        let spotLight = Object3D.spotLight(
            color: 0xffffff,
            intensity: 100,
            distance: 0,
            angle: CGFloat.pi / 6,
            penumbra: 1,
            decay: 2,
            map: map,
        )
        .position(x: 2.5, y: 5, z: 2.5)
        .castShadow()
        spotLight.shadow.mapSize.width = 1024
        spotLight.shadow.mapSize.height = 1024
        if let shadowCamera = spotLight.shadow.camera as? PerspectiveCamera {
            shadowCamera.near = 2
            shadowCamera.far = 10
        }
        spotLight.shadow.focus = 1
        spotLight.shadow.bias = -0.003
        spotLight.shadow.intensity = 1
        let groundGeometry = BufferGeometry.plane(width: 10, height: 10)
        groundGeometry.rotateX(-CGFloat.pi / 2)
        let ground = Mesh(geometry: groundGeometry) {
            .lambert(color: 0xbcbcbc)
        }
        .position(x: 0, y: -1, z: 0)
        .receiveShadow()
        let loaded = try await PLYLoader().loadAsync(
            assetRoot.appendingPathComponent("models/ply/binary/Lucy100k.ply").path
        )
        let geometry = loaded as? BufferGeometry ?? BufferGeometry()
        geometry.scale(0.0024, 0.0024, 0.0024)
        geometry.computeVertexNormals()
        let mesh = Mesh(geometry: geometry) {
            .lambert()
        }
        .rotation(x: 0, y: -CGFloat.pi / 2, z: 0)
        .position(x: 0, y: 0.8, z: 0)
        .castShadow()
        .receiveShadow()
        let scene = Scene {
            Object3D.hemisphereLight(skyColor: 0xffffff, groundColor: 0x8d8d8d, intensity: 0.25)
            spotLight
            ground
            mesh
        }
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.shadowMap.enabled = true
            },
            animate: { _, _ in
                spotLight.intensity = controls.spotIntensity
                spotLight.distance = controls.spotDistance
                spotLight.angle = controls.spotAngle
                spotLight.penumbra = controls.spotPenumbra
                spotLight.decay = controls.spotDecay
                spotLight.shadow.focus = controls.spotFocus
                spotLight.shadow.intensity = controls.spotShadowIntensity
                spotLight.map = controls.spotUseMap ? map : nil
            },
        )
    }
}
