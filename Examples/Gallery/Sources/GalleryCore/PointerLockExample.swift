import CoreGraphics
import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum PointerLockExample {
    static func make(assetRoot: URL) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 75, aspect: 16.0 / 10.0, near: 1, far: 1000)
            .position(x: 0, y: 10, z: 0)
        let planeGeometry = BufferGeometry.plane(width: 2000, height: 2000, widthSegments: 100, heightSegments: 100)
        planeGeometry.rotateX(-CGFloat.pi / 2)
        var rand = LCG(seed: 23)
        if let position = planeGeometry.getAttribute("position") as? BufferAttribute {
            for index in 0..<position.count {
                position.setX(index, position.getX(index) + CGFloat(rand.next()) * 20 - 10)
                position.setY(index, position.getY(index) + CGFloat(rand.next()) * 2)
                position.setZ(index, position.getZ(index) + CGFloat(rand.next()) * 20 - 10)
            }
            position.needsUpdate = true
        }
        let floorGeometry = planeGeometry.toNonIndexed()
        if let position = floorGeometry.getAttribute("position") as? BufferAttribute {
            var colorsFloor: [CGFloat] = []
            colorsFloor.reserveCapacity(position.count * 3)
            var color = Color()
            for _ in 0..<position.count {
                color.setHSL(
                    CGFloat(rand.next()) * 0.3 + 0.5,
                    0.75,
                    CGFloat(rand.next()) * 0.25 + 0.75,
                    SRGBColorSpace,
                )
                colorsFloor.append(contentsOf: [color.r, color.g, color.b])
            }
            floorGeometry.setAttribute("color", Float32BufferAttribute(colorsFloor, 3))
        }
        let floorMesh = Mesh(geometry: floorGeometry) {
            .basic(parameters: .init(vertexColors: true, color: 0xffffff))
        }
        let boxGeometry = BufferGeometry.box(width: 20, height: 20, depth: 20).toNonIndexed()
        if let position = boxGeometry.getAttribute("position") as? BufferAttribute {
            var colorsBox: [CGFloat] = []
            colorsBox.reserveCapacity(position.count * 3)
            var color = Color()
            for _ in 0..<position.count {
                color.setHSL(
                    CGFloat(rand.next()) * 0.3 + 0.5,
                    0.75,
                    CGFloat(rand.next()) * 0.25 + 0.75,
                    SRGBColorSpace,
                )
                colorsBox.append(contentsOf: [color.r, color.g, color.b])
            }
            boxGeometry.setAttribute("color", Float32BufferAttribute(colorsBox, 3))
        }
        var boxes: [Object3D] = []
        for _ in 0..<500 {
            var color = Color()
            color.setHSL(CGFloat(rand.next()) * 0.2 + 0.5, 0.75, CGFloat(rand.next()) * 0.25 + 0.75, SRGBColorSpace)
            let x = CGFloat(floor(rand.next() * 20 - 10)) * 20
            let y = CGFloat(floor(rand.next() * 20)) * 20 + 10
            let z = CGFloat(floor(rand.next() * 20 - 10)) * 20
            let box = Mesh(geometry: boxGeometry) {
                .phong(
                    parameters: .init(
                        vertexColors: true,
                        color: color,
                        specular: 0xffffff,
                        flatShading: true,
                    )
                )
            }
            .position(x: x, y: y, z: z)
            boxes.append(box)
        }
        let scene = Scene {
            Object3D.hemisphereLight(skyColor: 0xeeeeff, groundColor: 0x777788, intensity: 2.5)
                .position(x: 0.5, y: 1, z: 0.75)
            floorMesh
            boxes
        }
        .background(Color(0xffffff))
        .fog(Fog(0xffffff, 0, 750))
        return GalleryScene(scene: scene, camera: camera)
    }
}
