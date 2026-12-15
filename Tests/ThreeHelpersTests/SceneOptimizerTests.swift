import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SceneOptimizer")
struct SceneOptimizerTests {
    @Test("Batches compatible meshes into a BatchedMesh")
    func batchesMeshes() {
        let scene = Scene()
        let root = Group()
        scene.add(root)
        let material = MeshBasicMaterial()
        let geometry = BoxGeometry(1, 1, 1)
        for index in 0..<3 {
            let mesh = Mesh(geometry, material)
            mesh.position.x = CGFloat(index)
            root.add(mesh)
        }
        let singleMaterial = MeshBasicMaterial()
        singleMaterial.wireframe = true
        let single = Mesh(BoxGeometry(2, 2, 2), singleMaterial)
        scene.add(single)
        let optimizer = SceneOptimizer(scene)
        #expect(optimizer.debug == false)
        let optimized = optimizer.toBatchedMesh()
        #expect(optimized === scene)
        let batched = root.children.compactMap { $0 as? BatchedMesh }
        #expect(batched.count == 1)
        #expect(batched.first?.instanceCount == 3)
        #expect(scene.children.contains { $0 === single })
        #expect(root.children.count == 1)
    }

    @Test("Batches multiple geometries and keeps per-instance colors")
    func batchesMultipleGeometries() throws {
        let scene = Scene()
        let geometryA = BoxGeometry(1, 1, 1)
        let geometryB = BoxGeometry(2, 2, 2)
        let colors = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]
        for index in 0..<3 {
            let material = MeshBasicMaterial()
            material.color = colors[index]
            let geometry = index == 1 ? geometryB : geometryA
            let mesh = Mesh(geometry, material)
            mesh.position.x = CGFloat(index)
            scene.add(mesh)
        }
        let optimizer = SceneOptimizer(scene)
        _ = optimizer.toBatchedMesh()
        let batched = scene.children.compactMap { $0 as? BatchedMesh }
        #expect(batched.count == 1)
        guard let batch = batched.first else { return }
        #expect(batch.instanceCount == 3)
        #expect(batch.geometryCount == 2)
        #expect((batch.material as? MeshBasicMaterial)?.color == Color(1, 1, 1))
        for index in 0..<3 {
            let matrix = try batch.getMatrixAt(index)
            let color = try batch.getColorAt(index)
            #expect(matrix.elements[12] == CGFloat(index))
            #expect(color == colors[index])
        }
    }

    @Test("Batches Phong materials with per-instance colors")
    func batchesPhongMaterials() throws {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let colors = [Color(1, 0, 0), Color(0, 0, 1)]
        for (index, color) in colors.enumerated() {
            let material = MeshPhongMaterial()
            material.color = color
            let mesh = Mesh(geometry, material)
            mesh.position.x = CGFloat(index)
            scene.add(mesh)
        }
        _ = SceneOptimizer(scene).toBatchedMesh()
        guard let batch = scene.children.compactMap({ $0 as? BatchedMesh }).first else {
            Issue.record("Expected a BatchedMesh")
            return
        }
        #expect(batch.instanceCount == 2)
        #expect(try batch.getColorAt(0) == colors[0])
        #expect(try batch.getColorAt(1) == colors[1])
    }

    @Test("Separates materials with different properties")
    func separatesDifferentMaterials() {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let solid = MeshBasicMaterial()
        let wireframe = MeshBasicMaterial()
        wireframe.wireframe = true
        let hidden = MeshBasicMaterial()
        hidden.visible = false
        let covered = MeshBasicMaterial()
        covered.alphaToCoverage = true
        let emissiveA = MeshStandardMaterial()
        let emissiveB = MeshStandardMaterial()
        emissiveB.emissive = Color(1, 0, 0)
        for material in [solid, wireframe, hidden, covered, emissiveA, emissiveB] {
            let meshA = Mesh(geometry, material)
            meshA.position.x = 0
            let meshB = Mesh(geometry, material)
            meshB.position.x = 1
            scene.add(meshA, meshB)
        }
        _ = SceneOptimizer(scene).toBatchedMesh()
        let batched = scene.children.compactMap { $0 as? BatchedMesh }
        #expect(batched.count == 6)
        #expect(batched.allSatisfy { $0.instanceCount == 2 })
    }

    @Test("Keeps single meshes when batching")
    func singleMeshBatching() {
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        let optimizer = SceneOptimizer(scene, options: .init(debug: false))
        optimizer.toBatchedMesh()
        #expect(scene.children.count == 1)
        #expect(scene.children.first === mesh)
    }

    @Test("Instances meshes that share geometry and material")
    func instancesMeshes() throws {
        let scene = Scene()
        let root = Group()
        scene.add(root)
        let geometry = BoxGeometry(1, 1, 1)
        let colors = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)]
        var meshes: [Mesh] = []
        for index in 0..<3 {
            let material = MeshBasicMaterial()
            material.color = colors[index]
            let mesh = Mesh(geometry, material)
            mesh.name = "mesh\(index)"
            mesh.position.x = CGFloat(index)
            root.add(mesh)
            meshes.append(mesh)
        }
        let single = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        scene.add(single)
        let optimizer = SceneOptimizer(scene)
        let optimized = try optimizer.toInstancingMesh()
        #expect(optimized === scene)
        let instanced = root.children.compactMap { $0 as? InstancedMesh }
        #expect(instanced.count == 1)
        guard let instance = instanced.first else { return }
        #expect(instance.count == 3)
        #expect(instance.name == "mesh0_instanced")
        #expect(instance.geometry === geometry)
        #expect((instance.material as? MeshBasicMaterial)?.color == Color(1, 1, 1))
        #expect(instance.instanceColor != nil)
        for index in 0..<3 {
            let matrix = instance.getMatrixAt(index)
            #expect(matrix.elements[12] == CGFloat(index))
            #expect(instance.getColorAt(index) == colors[index])
        }
        #expect(scene.children.contains { $0 === single })
        for mesh in meshes {
            #expect(mesh.parent == nil)
        }
        #expect(root.children.count == 1)
    }

    @Test("Keeps single meshes when instancing")
    func singleMeshInstancing() throws {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        scene.add(mesh)
        var geometryDisposed = false
        var materialDisposed = false
        geometry.addEventListener("dispose") { _ in geometryDisposed = true }
        material.addEventListener("dispose") { _ in materialDisposed = true }
        let optimizer = SceneOptimizer(scene, options: .init(debug: false))
        let optimized = try optimizer.toInstancingMesh()
        #expect(optimized === scene)
        #expect(scene.children.count == 1)
        #expect(scene.children.first === mesh)
        #expect(mesh.parent === scene)
        #expect(!geometryDisposed)
        #expect(!materialDisposed)
    }

    @Test("Instances use transforms relative to the parent")
    func instanceMatricesRelativeToParent() throws {
        let scene = Scene()
        let group = Group()
        group.position.x = 10
        scene.add(group)
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        for index in 0..<2 {
            let mesh = Mesh(geometry, material)
            mesh.position.x = CGFloat(index)
            group.add(mesh)
        }
        _ = try SceneOptimizer(scene).toInstancingMesh()
        guard let instanced = group.children.compactMap({ $0 as? InstancedMesh }).first else {
            Issue.record("Expected an InstancedMesh")
            return
        }
        #expect(instanced.getMatrixAt(0).elements[12] == 0)
        #expect(instanced.getMatrixAt(1).elements[12] == 1)
        #expect(group.position.x == 10)
    }

    @Test("Instances meshes per shared geometry and material")
    func instancesSeparateGeometriesAndMaterials() throws {
        let scene = Scene()
        let material = MeshBasicMaterial()
        let geometryA = BoxGeometry(1, 1, 1)
        let geometryB = BoxGeometry(2, 2, 2)
        for index in 0..<2 {
            let meshA = Mesh(geometryA, material)
            meshA.position.x = CGFloat(index)
            let meshB = Mesh(geometryB, material)
            meshB.position.x = CGFloat(10 + index)
            scene.add(meshA, meshB)
        }
        _ = try SceneOptimizer(scene).toInstancingMesh()
        let instanced = scene.children.compactMap { $0 as? InstancedMesh }
        #expect(instanced.count == 2)
        #expect(instanced.contains { $0.geometry === geometryA && $0.count == 2 })
        #expect(instanced.contains { $0.geometry === geometryB && $0.count == 2 })
    }

    @Test("Does not instance meshes with different material properties")
    func instancesRespectMaterialProperties() throws {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let solid = MeshBasicMaterial()
        let wireframe = MeshBasicMaterial()
        wireframe.wireframe = true
        let emissiveA = MeshStandardMaterial()
        let emissiveB = MeshStandardMaterial()
        emissiveB.emissive = Color(1, 0, 0)
        for material in [solid, wireframe, emissiveA, emissiveB] {
            let meshA = Mesh(geometry, material)
            meshA.position.x = 0
            let meshB = Mesh(geometry, material)
            meshB.position.x = 1
            scene.add(meshA, meshB)
        }
        _ = try SceneOptimizer(scene).toInstancingMesh()
        let instanced = scene.children.compactMap { $0 as? InstancedMesh }
        #expect(instanced.count == 4)
        #expect(instanced.allSatisfy { $0.count == 2 })
    }

    @Test("Removes sources and disposes duplicate geometries and materials")
    func instancingDisposal() throws {
        let scene = Scene()
        let parent = Group()
        scene.add(parent)
        let sharedGeometry = BoxGeometry(1, 1, 1)
        let duplicateGeometry = BoxGeometry(1, 1, 1)
        let firstMaterial = MeshBasicMaterial()
        let secondMaterial = MeshBasicMaterial()
        let first = Mesh(sharedGeometry, firstMaterial)
        let second = Mesh(duplicateGeometry, secondMaterial)
        parent.add(first, second)
        var sharedGeometryDisposed = false
        var duplicateGeometryDisposed = false
        var firstMaterialDisposed = false
        var secondMaterialDisposed = false
        sharedGeometry.addEventListener("dispose") { _ in sharedGeometryDisposed = true }
        duplicateGeometry.addEventListener("dispose") { _ in duplicateGeometryDisposed = true }
        firstMaterial.addEventListener("dispose") { _ in firstMaterialDisposed = true }
        secondMaterial.addEventListener("dispose") { _ in secondMaterialDisposed = true }
        _ = try SceneOptimizer(scene).toInstancingMesh()
        #expect(!sharedGeometryDisposed)
        #expect(duplicateGeometryDisposed)
        #expect(firstMaterialDisposed)
        #expect(secondMaterialDisposed)
        #expect(first.parent == nil)
        #expect(second.parent == nil)
        let instanced = parent.children.compactMap { $0 as? InstancedMesh }
        #expect(instanced.count == 1)
        #expect(instanced.first?.count == 2)
        #expect(instanced.first?.geometry === sharedGeometry)
    }

    @Test("Removes groups that become empty during instancing")
    func removesEmptiedGroups() throws {
        let scene = Scene()
        let firstParent = Group()
        let secondParent = Group()
        scene.add(firstParent, secondParent)
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        firstParent.add(Mesh(geometry, material))
        firstParent.add(Mesh(geometry, material))
        secondParent.add(Mesh(geometry, material))
        _ = try SceneOptimizer(scene).toInstancingMesh()
        #expect(scene.children.count == 1)
        #expect(scene.children.first === firstParent)
        #expect(firstParent.children.compactMap { $0 as? InstancedMesh }.count == 1)
        #expect(secondParent.parent == nil)
    }

    @Test("Leaves existing InstancedMesh nodes untouched when instancing")
    func keepsExistingInstancedMesh() throws {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let existing = InstancedMesh(geometry, MeshBasicMaterial(), 4)
        scene.add(existing)
        let meshA = Mesh(geometry, MeshBasicMaterial())
        let meshB = Mesh(geometry, MeshBasicMaterial())
        scene.add(meshA, meshB)
        _ = try SceneOptimizer(scene).toInstancingMesh()
        #expect(existing.parent === scene)
        #expect(existing.count == 4)
        let instanced = scene.children.compactMap { $0 as? InstancedMesh }
        #expect(instanced.count == 2)
        #expect(instanced.contains { $0 === existing })
    }

    @Test("Removes empty nodes and disposes meshes")
    func emptyNodesAndDispose() {
        let scene = Scene()
        let emptyGroup = Group()
        let nested = Group()
        emptyGroup.add(nested)
        scene.add(emptyGroup)
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        scene.add(mesh)
        let optimizer = SceneOptimizer(scene)
        optimizer.disposeMeshes([mesh])
        optimizer.removeEmptyNodes(scene)
        #expect(mesh.parent == nil)
        #expect(scene.children.isEmpty)
    }

    @Test("Keeps non-empty groups when removing empty nodes")
    func removeEmptyNodesKeepsNonEmptyGroups() {
        let scene = Scene()
        let group = Group()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        group.add(mesh)
        scene.add(group)
        let emptyObject = Object3D()
        scene.add(emptyObject)
        SceneOptimizer(scene).removeEmptyNodes(scene)
        #expect(group.parent === scene)
        #expect(mesh.parent === group)
        #expect(emptyObject.parent == nil)
    }

    @Test("Disposes array materials")
    func disposesMaterialArray() {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let materialA = MeshBasicMaterial()
        let materialB = MeshBasicMaterial()
        let mesh = Mesh(geometry, [materialA, materialB])
        scene.add(mesh)
        var geometryDisposed = false
        var materialADisposed = false
        var materialBDisposed = false
        geometry.addEventListener("dispose") { _ in geometryDisposed = true }
        materialA.addEventListener("dispose") { _ in materialADisposed = true }
        materialB.addEventListener("dispose") { _ in materialBDisposed = true }
        SceneOptimizer(scene).disposeMeshes([mesh])
        #expect(mesh.parent == nil)
        #expect(geometryDisposed)
        #expect(materialADisposed)
        #expect(materialBDisposed)
    }

    @Test("Logs debug statistics without changing results")
    func debugLogging() throws {
        let scene = Scene()
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        for index in 0..<2 {
            let mesh = Mesh(geometry, material)
            mesh.position.x = CGFloat(index)
            scene.add(mesh)
        }
        let optimizer = SceneOptimizer(scene, options: .init(debug: true))
        #expect(optimizer.debug == true)
        _ = try optimizer.toInstancingMesh()
        #expect(scene.children.compactMap { $0 as? InstancedMesh }.count == 1)
    }

    @Test("Describes optimizer errors")
    func errorDescription() {
        let error = SceneOptimizerError.notImplemented("InstancedMesh optimization not implemented yet")
        #expect(error.errorDescription == "THREE.SceneOptimizer: InstancedMesh optimization not implemented yet")
    }
}
