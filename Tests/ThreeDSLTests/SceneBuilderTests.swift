import CoreGraphics
import Testing
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ThreeDSL scene builders")
struct SceneBuilderTests {
    @Test("Scene builder matches manual construction")
    func sceneBuilderMatchesManualConstruction() {
        let scene = Scene {
            Mesh(
                geometry: BoxGeometry(1, 1, 1),
                material: MeshStandardMaterial(parameters: .init(color: 0x00ff00, roughness: 0.5, metalness: 0.25)),
            )
            .position(x: 1, y: 2, z: 3)
            .rotation(x: 0.1, y: 0.2, z: 0.3)
            .scale(x: 2, y: 2, z: 2)
            .name("cube")
            .castShadow()
            .receiveShadow()
            .renderOrder(3)
            Group {
                Mesh(geometry: SphereGeometry()) {
                    MeshStandardMaterial(parameters: .init(color: 0x0000ff))
                }
                .name("nested")
                .position(x: 0, y: -1, z: 0)
            }
            .name("group")
            .position(x: 4, y: 5, z: 6)
            .visible(false)
            Object3D.perspectiveCamera(fov: 60, aspect: 1.5, near: 0.5, far: 500)
                .position(x: 0, y: 1, z: 10)
                .name("camera")
            AmbientLight(0xffffff, 0.4)
            DirectionalLight(0xffffff, 0.8)
                .position(x: 2, y: 3, z: 4)
                .castShadow()
        }

        let manualScene = Scene()
        let cube = Mesh(
            BoxGeometry(1, 1, 1),
            MeshStandardMaterial(parameters: .init(color: 0x00ff00, roughness: 0.5, metalness: 0.25)),
        )
        cube.position.set(1, 2, 3)
        cube.rotation.set(0.1, 0.2, 0.3)
        cube.scale.set(2, 2, 2)
        cube.name = "cube"
        cube.castShadow = true
        cube.receiveShadow = true
        cube.renderOrder = 3
        manualScene.add(cube)

        let group = Group()
        let nested = Mesh(
            SphereGeometry(),
            MeshStandardMaterial(parameters: .init(color: 0x0000ff)),
        )
        nested.name = "nested"
        nested.position.set(0, -1, 0)
        group.add(nested)
        group.name = "group"
        group.position.set(4, 5, 6)
        group.visible = false
        manualScene.add(group)

        let camera = PerspectiveCamera(60, 1.5, 0.5, 500)
        camera.position.set(0, 1, 10)
        camera.name = "camera"
        manualScene.add(camera)

        manualScene.add(AmbientLight(0xffffff, 0.4))
        let directional = DirectionalLight(0xffffff, 0.8)
        directional.position.set(2, 3, 4)
        directional.castShadow = true
        manualScene.add(directional)

        #expect(scene.type == "Scene")
        #expect(scene.isScene)
        #expect(scene.children.count == manualScene.children.count)
        #expect(scene.children.count == 5)

        #expect(scene.children[0] is Mesh)
        #expect(scene.children[1] is Group)
        #expect(scene.children[2] is PerspectiveCamera)
        #expect(scene.children[3] is AmbientLight)
        #expect(scene.children[4] is DirectionalLight)

        guard let builtCube = scene.children[0] as? Mesh,
            let builtGroup = scene.children[1] as? Group,
            let builtCamera = scene.children[2] as? PerspectiveCamera,
            let builtAmbient = scene.children[3] as? AmbientLight,
            let builtDirectional = scene.children[4] as? DirectionalLight
        else {
            Issue.record("Unexpected child types in built scene")
            return
        }

        #expect(builtCube.type == cube.type)
        #expect(type(of: builtCube.geometry) == BoxGeometry.self)
        #expect(type(of: builtCube.geometry) == type(of: cube.geometry))
        #expect(builtCube.position == cube.position)
        #expect(builtCube.rotation.x == cube.rotation.x)
        #expect(builtCube.rotation.y == cube.rotation.y)
        #expect(builtCube.rotation.z == cube.rotation.z)
        #expect(builtCube.scale == cube.scale)
        #expect(builtCube.name == cube.name)
        #expect(builtCube.castShadow == true)
        #expect(builtCube.receiveShadow == true)
        #expect(builtCube.renderOrder == cube.renderOrder)
        #expect(builtCube.parent === scene)

        guard let standard = builtCube.material as? MeshStandardMaterial,
            let manualStandard = cube.material as? MeshStandardMaterial
        else {
            Issue.record("Expected standard materials")
            return
        }
        #expect(standard.color == Color(0x00ff00))
        #expect(standard.color == manualStandard.color)
        #expect(standard.roughness == 0.5)
        #expect(standard.metalness == 0.25)
        #expect(standard.roughness == manualStandard.roughness)

        #expect(builtGroup.name == group.name)
        #expect(builtGroup.position == group.position)
        #expect(builtGroup.visible == false)
        #expect(builtGroup.children.count == 1)
        #expect(builtGroup.children[0].name == nested.name)
        #expect(builtGroup.children[0].parent === builtGroup)
        #expect(type(of: builtGroup.children[0]) == Mesh.self)
        #expect((builtGroup.children[0] as? Mesh)?.geometry is SphereGeometry)
        let builtNestedStandard = (builtGroup.children[0] as? Mesh)?.material as? MeshStandardMaterial
        #expect(builtNestedStandard?.color == Color(0x0000ff))
        let nestedStandard = nested.material as? MeshStandardMaterial
        #expect(nestedStandard?.color == Color(0x0000ff))

        #expect(builtCamera.type == "PerspectiveCamera")
        #expect(builtCamera.fov == 60)
        #expect(builtCamera.aspect == 1.5)
        #expect(builtCamera.near == 0.5)
        #expect(builtCamera.far == 500)
        #expect(builtCamera.name == "camera")
        #expect(builtCamera.position == camera.position)
        #expect(builtCamera.parent === scene)

        #expect(builtAmbient.color == Color(0xffffff))
        #expect(builtAmbient.intensity == 0.4)
        #expect(builtDirectional.intensity == 0.8)
        #expect(builtDirectional.position == directional.position)
        #expect(builtDirectional.castShadow)
        #expect(builtDirectional.parent === scene)
    }

    @Test("Builders support arrays, optionals, if/else, if without else, and loops")
    func buildersSupportControlFlow() {
        let includeIfBranch = true
        let includeElseBranch = false
        let presentNode: Object3D? = Mesh(
            BoxGeometry(),
            MeshBasicMaterial(parameters: .init(color: 0xff0000)),
        )
        .name("optional-present")
        let absentNode: Object3D? = nil
        let emptyCondition = false

        let scene = Scene {
            if includeIfBranch {
                Mesh(BoxGeometry(), MeshBasicMaterial()).name("if-branch")
            } else {
                Mesh(SphereGeometry(), MeshBasicMaterial()).name("holes-branch")
            }

            if includeElseBranch {
                Mesh(BoxGeometry(), MeshBasicMaterial()).name("if-branch-2")
            } else {
                Group {
                    Mesh(ConeGeometry(), MeshBasicMaterial()).name("cone")
                }
                .name("else-group")
            }

            if emptyCondition {
                Mesh(BoxGeometry(), MeshBasicMaterial()).name("never")
            }

            if let presentNode {
                presentNode
            }

            absentNode

            for index in 0..<3 {
                Mesh(BoxGeometry(), MeshBasicMaterial())
                    .name("loop-\(index)")
                    .position(x: CGFloat(index), y: 0, z: 0)
            }

            [Object3D().name("array-a"), Group().name("array-b")]
        }

        #expect(
            scene.children.map(\.name) == [
                "if-branch",
                "else-group",
                "optional-present",
                "loop-0",
                "loop-1",
                "loop-2",
                "array-a",
                "array-b",
            ]
        )
        #expect(scene.children[1] is Group)
        #expect((scene.children[1] as? Group)?.children.first?.name == "cone")
        #expect(scene.children[3].position.x == 0)
        #expect(scene.children[4].position.x == 1)
        #expect(scene.children[5].position.x == 2)
        #expect(type(of: scene.children[6]) == Object3D.self)
        #expect(scene.children[7] is Group)
        #expect(scene.children.allSatisfy { $0.parent === scene })

        let group = Group {
            for index in 0..<2 {
                Mesh(BoxGeometry(), MeshBasicMaterial()).name("child-\(index)")
            }
            if includeIfBranch {
                Mesh(SphereGeometry(), MeshBasicMaterial()).name("conditional")
            }
            absentNode
        }
        #expect(group.children.map(\.name) == ["child-0", "child-1", "conditional"])
        #expect(group.children.allSatisfy { $0.parent === group })
    }

    @Test("Empty scene and object camera factories")
    func emptySceneAndCameraFactories() {
        let emptyScene = Scene {}
        #expect(emptyScene.children.isEmpty)
        #expect(emptyScene.type == "Scene")

        let camera = Object3D.perspectiveCamera()
        #expect(type(of: camera) == PerspectiveCamera.self)
        #expect(camera.fov == 50)
        #expect(camera.aspect == 1)
        #expect(camera.near == 0.1)
        #expect(camera.far == 2000)
        #expect(camera.type == "PerspectiveCamera")

        let orthographic = Object3D.orthographicCamera(
            left: -2,
            right: 2,
            top: 1.5,
            bottom: -1.5,
            near: 0.5,
            far: 50,
        )
        #expect(type(of: orthographic) == OrthographicCamera.self)
        #expect(orthographic.left == -2)
        #expect(orthographic.right == 2)
        #expect(orthographic.top == 1.5)
        #expect(orthographic.bottom == -1.5)
        #expect(orthographic.near == 0.5)
        #expect(orthographic.far == 50)

        let scene = Scene {
            .perspectiveCamera(fov: 45, aspect: 1.25, near: 1, far: 100)
                .position(x: 0, y: 0, z: 3)
            Object3D.orthographicCamera(left: -3, right: 3, top: 2, bottom: -2, near: 0.2, far: 200)
        }
        #expect(scene.children.count == 2)
        #expect(scene.children[0] is PerspectiveCamera)
        #expect(scene.children[1] is OrthographicCamera)
        #expect((scene.children[0] as? PerspectiveCamera)?.fov == 45)
        #expect((scene.children[0] as? PerspectiveCamera)?.position == Vector3(0, 0, 3))
    }
}
