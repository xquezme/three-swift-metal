import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum PortalExample {
    static func make(assetRoot: URL) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 45, aspect: 16.0 / 10.0, near: 1, far: 5000)
            .position(x: 0, y: 75, z: 160)
        let planeGeo = BufferGeometry.plane(width: 100.1, height: 100.1)
        let portalPlane = Plane(Vector3(0, 0, 1), 0.0)
        let geometry = BufferGeometry.icosahedron(radius: 5, detail: 0)
        let material = Material.phong(
            parameters: .init(
                clippingPlanes: [portalPlane],
                clipShadows: true,
                color: 0xffffff,
                emissive: 0x333333,
                flatShading: true,
            )
        )
        let smallSphereOne = Mesh(geometry: geometry, material: material)
        let smallSphereTwo = Mesh(geometry: geometry, material: material)
        let portalCamera = Object3D.perspectiveCamera(fov: 45, aspect: 1.0, near: 0.1, far: 500.0)
        let leftPortalTexture = try MetalRenderTarget(width: 256, height: 256)
        let leftPortal = Mesh(geometry: planeGeo) {
            .basic(parameters: .init(map: leftPortalTexture.texture))
        }
        .position(x: -30, y: 20, z: 0)
        .scale(0.35)
        let rightPortalTexture = try MetalRenderTarget(width: 256, height: 256)
        let rightPortal = Mesh(geometry: planeGeo) {
            .basic(parameters: .init(map: rightPortalTexture.texture))
        }
        .position(x: 30, y: 20, z: 0)
        .scale(0.35)
        let planeTop = Mesh(geometry: planeGeo) {
            .phong(color: 0xffffff)
        }
        .position(x: 0, y: 100, z: 0)
        .rotateX(CGFloat.pi / 2)
        let planeBottom = Mesh(geometry: planeGeo) {
            .phong(color: 0xffffff)
        }
        .rotateX(-CGFloat.pi / 2)
        let planeFront = Mesh(geometry: planeGeo) {
            .phong(color: 0x7f7fff)
        }
        .position(x: 0, y: 50, z: 50)
        .rotateY(CGFloat.pi)
        let planeBack = Mesh(geometry: planeGeo) {
            .phong(color: 0xff7fff)
        }
        .position(x: 0, y: 50, z: -50)
        let planeRight = Mesh(geometry: planeGeo) {
            .phong(color: 0x00ff00)
        }
        .position(x: 50, y: 50, z: 0)
        .rotateY(-CGFloat.pi / 2)
        let planeLeft = Mesh(geometry: planeGeo) {
            .phong(color: 0xff0000)
        }
        .position(x: -50, y: 50, z: 0)
        .rotateY(CGFloat.pi / 2)
        let mainLight = Object3D.pointLight(color: 0xe7e7e7, intensity: 2.5, distance: 250, decay: 0)
            .position(x: 0, y: 60, z: 0)
        let greenLight = Object3D.pointLight(color: 0x00ff00, intensity: 0.5, distance: 1000, decay: 0)
            .position(x: 550, y: 50, z: 0)
        let redLight = Object3D.pointLight(color: 0xff0000, intensity: 0.5, distance: 1000, decay: 0)
            .position(x: -550, y: 50, z: 0)
        let blueLight = Object3D.pointLight(color: 0xbbbbfe, intensity: 0.5, distance: 1000, decay: 0)
            .position(x: 0, y: 50, z: 550)
        let scene = Scene {
            smallSphereOne
            smallSphereTwo
            portalCamera
            leftPortal
            rightPortal
            planeTop
            planeBottom
            planeFront
            planeBack
            planeRight
            planeLeft
            mainLight
            greenLight
            redLight
            blueLight
        }
        var reflected = Vector3()
        var bottomLeft = Vector3()
        var bottomRight = Vector3()
        var topLeft = Vector3()
        func renderPortal(
            _ thisPortal: Mesh,
            _ otherPortal: Mesh,
            _ target: MetalRenderTarget,
            _ renderer: MetalRenderer,
        ) {
            reflected.set(camera.position.x, camera.position.y, camera.position.z)
            thisPortal.worldToLocal(&reflected)
            reflected.x *= -1
            reflected.z *= -1
            otherPortal.localToWorld(&reflected)
            portalCamera.position.copy(reflected)
            bottomLeft.set(50.05, -50.05, 0)
            otherPortal.localToWorld(&bottomLeft)
            bottomRight.set(-50.05, -50.05, 0)
            otherPortal.localToWorld(&bottomRight)
            topLeft.set(50.05, 50.05, 0)
            otherPortal.localToWorld(&topLeft)
            portalCamera.aspect = 1
            portalCamera.lookAt(otherPortal.position.x, otherPortal.position.y, otherPortal.position.z)
            renderer.setRenderTarget(target)
            thisPortal.visible = false
            renderer.render(scene, portalCamera)
            thisPortal.visible = true
            _ = bottomLeft
            _ = bottomRight
            _ = topLeft
        }
        let animate: (MetalRenderer, Double) -> Void = { renderer, time in
            let t = CGFloat(time) * 10
            smallSphereOne.position.set(cos(t * 0.1) * 30, abs(cos(t * 0.2)) * 20 + 5, sin(t * 0.1) * 30)
            smallSphereOne.rotation.y = CGFloat.pi / 2 - t * 0.1
            smallSphereOne.rotation.z = t * 0.8
            smallSphereTwo.position.set(cos(t * 0.1 + 3) * 30, abs(cos(t * 0.2 + 3)) * 20 + 5, sin(t * 0.1 + 3) * 30)
            renderPortal(leftPortal, rightPortal, leftPortalTexture, renderer)
            renderPortal(rightPortal, leftPortal, rightPortalTexture, renderer)
            renderer.setRenderTarget(nil)
        }
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.toneMapping = ACESFilmicToneMapping
            },
            animate: animate,
        )
    }
}
