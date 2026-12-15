#if canImport(Metal)
    import Testing
    import ThreeCore
    import ThreeMaterials
    import ThreeObjects
    import CoreGraphics
    @testable import ThreeRenderMetal

    /// Tests render-list classification, insertion, ordering, and sorting in `SceneRenderList`.
    ///
    /// `SceneRenderList` is created for each render pass and exposes `append` and `sort`.
    @MainActor
    @Suite("WebGLRenderLists")
    struct RenderListTests {
        private func item(
            id: Int,
            material: Material,
            groupOrder: Int = 0,
            renderOrder: Int = 0,
            z: CGFloat = 0,
        ) -> SceneRenderItem {
            SceneRenderItem(
                object: Object3D(),
                kind: .mesh,
                geometry: nil,
                material: material,
                groupOrder: groupOrder,
                renderOrder: renderOrder,
                z: z,
                id: id,
            )
        }

        @Test("opaque and transparent lists start empty and classify appended items")
        func appendClassification() {
            var list = SceneRenderList()
            #expect(list.opaque.isEmpty)
            #expect(list.transparent.isEmpty)

            let transparentMaterial = MeshBasicMaterial()
            transparentMaterial.transparent = true
            let opaqueMaterial = MeshBasicMaterial()

            list.append(item(id: 1, material: transparentMaterial))
            list.append(item(id: 2, material: opaqueMaterial))
            #expect(list.transparent.count == 1)
            #expect(list.opaque.count == 1)
            #expect(list.transparent[0].id == 1)
            #expect(list.opaque[0].id == 2)
        }

        @Test("sort orders opaque items forward and transparent items backward")
        func sortLists() {
            var list = SceneRenderList()
            let transparentMaterial = MeshBasicMaterial()
            transparentMaterial.transparent = true
            let opaqueMaterial = MeshBasicMaterial()

            for id in [4, 5, 2, 3] {
                list.append(item(id: id, material: transparentMaterial, z: CGFloat(id)))
                list.append(item(id: id, material: opaqueMaterial, z: CGFloat(id)))
            }

            list.sort()

            #expect(list.opaque.map(\.id) == [2, 3, 4, 5])
            #expect(list.transparent.map(\.id) == [5, 4, 3, 2])
        }
    }
#endif
