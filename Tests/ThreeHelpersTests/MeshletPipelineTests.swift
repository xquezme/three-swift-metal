import CoreGraphics
import Metal
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects

@MainActor
@Suite("MeshletPipeline")
struct MeshletPipelineTests {
    private func makeGridGeometry() -> (positions: [Vector3], indices: [UInt32]) {
        var positions: [Vector3] = []
        for y in 0..<3 {
            for x in 0..<3 {
                positions.append(Vector3(CGFloat(x) - 1, CGFloat(y) - 1, 0))
            }
        }
        var indices: [UInt32] = []
        for y in 0..<2 {
            for x in 0..<2 {
                let a = UInt32(y * 3 + x)
                let b = a + 1
                let d = a + 3
                let c = d + 1
                indices.append(contentsOf: [a, b, c, a, c, d])
            }
        }
        return (positions, indices)
    }

    private func makeBoxScene() -> (scene: Scene, camera: PerspectiveCamera, mesh: Mesh) {
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        material.color = Color(1, 0, 0)
        let mesh = Mesh(geometry, material)
        let scene = Scene()
        scene.add(mesh)
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        camera.position.set(0, 0, 3)
        camera.updateMatrixWorld(true)
        camera.updateProjectionMatrix()
        return (scene, camera, mesh)
    }

    @Test("Clusters connected triangles with bounds and cone data")
    func clustering() throws {
        let grid = makeGridGeometry()
        #expect(MeshletClusterizer.meshletSize == 64)
        #expect(MeshletClusterizer.maxMeshletVertices == 192)
        #expect(MeshletClusterizer.maxLODs == 6)

        let set = try MeshletClusterizer.cluster(positions: grid.positions, indices: grid.indices)
        #expect(set.levels.count == 1)
        #expect(set.triangleCount == 8)
        #expect(set.clusters.count == 1)
        let cluster = set.clusters[0]
        #expect(cluster.triangleCount == 8)
        #expect(cluster.vertexIndices.count == 9)
        #expect(cluster.radius > 0)
        #expect(abs(cluster.center.x) < 0.001)
        #expect(abs(cluster.center.y) < 0.001)
        #expect(abs(cluster.coneAxis.z - 1) < 0.001)
        #expect(cluster.coneCutoff >= 0 && cluster.coneCutoff <= 1)
        #expect(cluster.coneCutoff < 0.001)
        #expect(cluster.backfaceRatio == 1)
        #expect(set.boundingBox.min.x == -1)
        #expect(set.boundingBox.max.y == 1)
        #expect(set.boundingSphere.radius > 1)

        let split = try MeshletClusterizer.cluster(
            positions: grid.positions,
            indices: grid.indices,
            maxTriangles: 2,
            maxVertices: 6,
        )
        #expect(split.clusters.count == 4)
        #expect(split.clusters.allSatisfy { $0.triangleCount <= 2 && $0.vertexIndices.count <= 6 })
        #expect(split.clusters.map { $0.triangleCount }.reduce(0, +) == 8)
        #expect(split.triangleCount == 8)

        let convex = try MeshletClusterizer.cluster(
            positions: [Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(0, 1, 0)],
            normals: [Vector3(0, 0, 1), Vector3(0, 0, 1), Vector3(0, 0, 1)],
        )
        #expect(convex.clusters.count == 1)
        #expect(convex.clusters[0].coneAxis.z > 0.99)
        #expect(convex.triangleCount == 1)

        #expect(throws: MeshletPipelineError.self) {
            try MeshletClusterizer.cluster(positions: [], indices: [])
        }
        #expect(throws: MeshletPipelineError.self) {
            try MeshletClusterizer.cluster(positions: [Vector3(), Vector3(), Vector3()], indices: [0, 1, 9])
        }
    }

    @Test("Simplifies levels of detail and builds meshlet geometry data")
    func clusteringLODs() throws {
        let grid = makeGridGeometry()
        let set = try MeshletClusterizer.clusterWithLODs(positions: grid.positions, indices: grid.indices)
        #expect(set.levels.count == 6)
        let counts = set.levels.map { $0.triangles.count }
        #expect(counts[0] == 8)
        for index in 1..<counts.count {
            #expect(counts[index] <= counts[index - 1])
            #expect(set.levels[index].error >= set.levels[index - 1].error)
        }
        for (index, level) in set.levels.enumerated() {
            #expect(level.clusters.allSatisfy { $0.triangleCount <= 64 })
            let total = level.clusters.reduce(0) { $0 + $1.triangleCount }
            #expect(total == level.triangles.count)
            #expect(level.targetRatio == MeshletClusterizer.lodRatios[index])
            for cluster in level.clusters {
                #expect(cluster.radius >= 0 || index > 0)
                #expect(cluster.coneAxis.length() > 0)
                #expect(cluster.coneCutoff >= 0 && cluster.coneCutoff <= 1)
            }
        }

        let geometry = BoxGeometry(1, 1, 1)
        geometry.setAttribute("color", Float32BufferAttribute([CGFloat](repeating: 1, count: 72), 3))
        let data = try MeshletClusterizer.createMeshletData(from: geometry)
        #expect(data.stride == 3)
        #expect(data.chunkCount == 36)
        #expect(data.maxChunks == 6)
        #expect(data.lodOffsets.count == 6)
        #expect(data.lodOffsets[0].y > 0)
        #expect(data.lodOffsets[1].y > 0)
        #expect(data.lodTriangleEnds[0] == Int(data.lodOffsets[0].y))
        #expect(data.chunkArray.count == data.chunkCount * 8)
        let bounds = data.chunkBounds(0)
        #expect(bounds.w > 0)
        let cone = data.chunkCone(0)
        #expect(cone.w >= 0 && cone.w <= 1)
        #expect(abs(Vector3(cone.x, cone.y, cone.z).length() - 1) < 0.001)
        #expect(data.indexArray.count % (MeshletClusterizer.meshletSize * 3) == 0)
        #expect(data.hasAttribute("color"))
        #expect(data.layoutKey.hasPrefix("color:3|"))
        #expect(data.boundingSphere.radius > 0)

        var group = GeometryGroup(start: 0, count: 6, materialIndex: 0)
        let subset = try MeshletClusterizer.createMeshlets(from: geometry, group: group)
        #expect(subset.lodOffsets[0].y == 64)
        #expect(subset.indexArray.count == 6 * 64 * 3)
        #expect(subset.maxChunks == 1)
        group.count = 999
        let clamped = try MeshletClusterizer.createMeshletData(from: geometry, group: group)
        #expect(clamped.lodOffsets[0].y == 384)
        #expect(clamped.indexArray.count == 36 * 64 * 3)
        #expect(clamped.maxChunks == 6)
        #expect(clamped.hasAttribute("color"))

        let empty = BufferGeometry()
        #expect(throws: MeshletPipelineError.self) {
            try MeshletClusterizer.createMeshletData(from: empty)
        }
    }

    @Test("Compacts batch instances and grows capacity")
    func batch() throws {
        let geometry = BoxGeometry(1, 1, 1)
        geometry.setAttribute("color", Float32BufferAttribute([CGFloat](repeating: 1, count: 72), 3))
        let clusters = try MeshletClusterizer.createMeshletData(from: geometry)
        let material = MeshBasicMaterial()
        let parameters = MeshletBatch.Parameters(debug: true, maxChunks: 2)
        let batch = MeshletBatch(
            clusters: clusters,
            material: material,
            receiveShadow: true,
            capacity: 1,
            parameters: parameters,
        )
        #expect(batch.debug)
        #expect(batch.receiveShadow)
        #expect(batch.lodCount == clusters.lodCount)
        #expect(batch.maxChunks == 2)
        #expect(batch.cone)
        #expect(!batch.deformed)
        #expect(!batch.gpuTransform)
        #expect(batch.attributeLayout["color"]?.offset == 2)
        #expect(batch.attributeLayout["color"]?.itemSize == 3)
        #expect(batch.count == 0)

        let mesh = Mesh(geometry, material)
        mesh.position.set(3, 0, 0)
        let hidden = Mesh(geometry, material)
        hidden.visible = false
        let second = Mesh(geometry, material)
        second.position.set(-2, 0, 0)
        let scene = Scene()
        scene.add(mesh, hidden, second)
        scene.updateMatrixWorld(true)

        batch.update([mesh, hidden])
        #expect(batch.count == 1)
        #expect(batch.capacity == 1)
        #expect(batch.instances[0].matrixWorld.elements[12] == 3)
        #expect(batch.instances[0].frustumCulled == mesh.frustumCulled)
        #expect(batch.vertexBuffer != nil || MTLCreateSystemDefaultDevice() == nil)
        #expect(batch.indexBuffer != nil || MTLCreateSystemDefaultDevice() == nil)
        #expect(batch.chunkBuffer != nil || MTLCreateSystemDefaultDevice() == nil)
        #expect(batch.instanceBuffer != nil || MTLCreateSystemDefaultDevice() == nil)

        batch.update([mesh, second])
        #expect(batch.count == 2)
        #expect(batch.capacity >= 2)
        #expect(batch.instances[1].matrixWorld.elements[12] == -2)
        #expect(batch.instances[0].previousMatrixWorld.elements[12] == 3)

        mesh.position.set(4, 0, 0)
        scene.updateMatrixWorld(true)
        batch.update([mesh])
        #expect(batch.count == 1)
        #expect(batch.instances[0].matrixWorld.elements[12] == 4)
        #expect(batch.instances[0].previousMatrixWorld.elements[12] == 3)

        let instanced = InstancedMesh(geometry, material, 3)
        for index in 0..<3 {
            var matrix = Matrix4()
            matrix.makeTranslation(CGFloat(index) * 2, 0, 0)
            instanced.setMatrixAt(index, matrix)
        }
        let instancedScene = Scene()
        instancedScene.add(instanced)
        instancedScene.updateMatrixWorld(true)
        batch.update([instanced])
        #expect(batch.count == 3)
        #expect(batch.capacity >= 3)
        #expect(batch.instanced)
        #expect(batch.instances[2].instanceIndex == 2)
        #expect(batch.instances[2].matrixWorld.elements[12] == 4)

        let empty: [Object3D] = []
        batch.update(empty)
        #expect(batch.count == 0)
        batch.dispose()
        #expect(batch.count == 0)
        #expect(batch.vertexBuffer == nil)
        #expect(batch.instanceBuffer == nil)
        #expect(batch.capacity == 0)

        let culling = MeshletCulling(capacity: MeshletCullingCapacity(batches: 1, objects: 4))
        let culledBatch = MeshletBatch(clusters: clusters, material: material, culling: culling)
        #expect(culledBatch.added)
        #expect(culling.batches.count == 1)
        let rejected = MeshletBatch(clusters: clusters, material: material, culling: culling)
        #expect(!rejected.added)
        #expect(culling.batches.count == 1)
        culling.dispose()
    }

    @Test("Packs and resolves visibility buffers")
    func visibilityResolve() throws {
        let pipeline = VisibilityBufferDrawingPipeline()
        #expect(pipeline.maxRasterSize == 8)
        #expect(pipeline.maxInstances == 1 << 17)
        #expect(VisibilityBufferDrawingPipeline.MAX_TRIANGLES == 1 << 16)
        #expect(pipeline.isVisibilityBufferDrawingPipeline)
        #expect(pipeline.isMeshletDrawingPipeline)

        let view = pipeline.createView(width: 4, height: 4, occlusion: true)
        #expect(view.width == 4)
        #expect(view.height == 4)
        #expect(view.occlusion != nil)
        #expect(view.screenTri.count == 16)
        #expect(view.screenInst.count == 16)
        if MTLCreateSystemDefaultDevice() != nil {
            #expect(view.screenTriTexture != nil)
            #expect(view.screenInstTexture != nil)
        }
        #expect(view.packedTriangle(x: 1, y: 1) == 0)

        view.write(x: 1, y: 2, triangleIndex: 3, instanceIndex: 0, depth: 0.75)
        #expect(view.triangleIndex(x: 1, y: 2) == 3)
        #expect(view.instanceIndex(x: 1, y: 2) == 0)
        let firstDepth = try #require(view.depth(x: 1, y: 2))
        #expect(firstDepth > 0.75 && firstDepth < 0.85)

        view.write(x: 1, y: 2, triangleIndex: 5, instanceIndex: 1, depth: 0.25)
        #expect(view.triangleIndex(x: 1, y: 2) == 5)
        #expect(view.instanceIndex(x: 1, y: 2) == 1)
        let secondDepth = try #require(view.depth(x: 1, y: 2))
        #expect(secondDepth > 0.2 && secondDepth < 0.3)

        view.write(x: 1, y: 2, triangleIndex: 9, instanceIndex: 0, depth: 0.9)
        #expect(view.triangleIndex(x: 1, y: 2) == 5)
        #expect(view.instanceIndex(x: 1, y: 2) == 1)

        let red = Color(1, 0, 0)
        let green = Color(0, 1, 0)
        let clear = Color(0, 0, 1)
        let result = pipeline.resolve(view, instanceColors: [red, green], clearColor: clear)
        #expect(result.width == 4)
        #expect(result.height == 4)
        #expect(result.pixels.count == 64)
        #expect(result.depth.count == 16)
        let topDownY = 4 - 1 - 2
        let color = try #require(result.colorAt(x: 1, y: topDownY))
        #expect(color.g > 0.99)
        #expect(color.r < 0.01)
        let depth = try #require(result.depthAt(x: 1, y: topDownY))
        #expect(depth > 0.2 && depth < 0.3)
        let background = try #require(result.colorAt(x: 0, y: 0))
        #expect(background.b > 0.99)
        #expect(background.r < 0.01)

        let debug = pipeline.resolve(view, instanceColors: [red, green], debug: true)
        let debugColor = try #require(debug.colorAt(x: 1, y: topDownY))
        let expected = debugHashColor(cluster: 5 / 64, instance: 1)
        #expect(abs(debugColor.r - expected.r) < 0.01)
        #expect(abs(debugColor.g - expected.g) < 0.01)
        #expect(abs(debugColor.b - expected.b) < 0.01)

        let roundTrip = VisibilityBufferView.unpackDepth(
            VisibilityBufferView.packDepth(0.4, maxValue: VisibilityBufferView.DEPTH_TRI_MAX),
            maxValue: VisibilityBufferView.DEPTH_TRI_MAX,
        )
        #expect(abs(roundTrip - 0.4) < 0.001)

        view.clear()
        #expect(view.packedTriangle(x: 1, y: 2) == 0)
        #expect(view.packedInstance(x: 1, y: 2) == 0)
        view.dispose()
    }

    @Test("Creates debug, draw, and alpha depth materials")
    func materials() throws {
        let debug = createDebugMaterial(cluster: 1, instance: 2)
        #expect(debug.isNodeMaterial)
        #expect(!debug.toneMapped)
        #expect(!debug.fog)
        let debugNode = try #require(debug.colorNode as? InputNode)
        let debugColor = try #require(debugNode.value as? Color)
        let expected = debugHashColor(cluster: 1, instance: 2)
        #expect(abs(debugColor.r - expected.r) < 0.001)
        #expect(abs(debugColor.g - expected.g) < 0.001)
        #expect(abs(debugColor.b - expected.b) < 0.001)
        #expect(expected.r >= 0.2 && expected.r <= 1)
        #expect(debugHashColor(cluster: 1, instance: 2) != debugHashColor(cluster: 2, instance: 2))

        let nodeDebug = createDebugMaterial(cluster: uint(1), instance: uint(2))
        #expect(nodeDebug.colorNode != nil)
        #expect(nodeDebug.toneMapped == false)
        let program = try nodeDebug.buildShaderProgram()
        #expect(program.source.contains("747796405") || program.source.contains("277803737") || !program.source.isEmpty)

        let source = MeshBasicMaterial()
        source.name = "source"
        source.color = Color(1, 0, 0)
        source.opacity = 0.5
        source.alphaTest = 0.25
        source.toneMapped = false
        let draw = createDrawMaterial(source: source)
        #expect(draw !== source)
        #expect(draw.id != source.id)
        #expect(draw.isNodeMaterial)
        #expect(draw.name == source.name)
        #expect(abs(draw.color.r - 1) < 0.001)
        #expect(abs(draw.opacity - 0.5) < 0.001)
        #expect(abs(draw.alphaTest - 0.25) < 0.001)
        #expect(draw.toneMapped == false)
        #expect(draw.type == "MeshBasicNodeMaterial")

        source.color = Color(0, 1, 0)
        let linked = try #require(draw as? MeshletDrawMaterial)
        linked.syncFromSource()
        #expect(abs(draw.color.g - 1) < 0.001)
        linked.color = Color(0, 0, 1)
        #expect(abs(source.color.g - 1) < 0.001)

        let nodeSource = MeshBasicNodeMaterial()
        nodeSource.colorNode = color(0x00ff00)
        nodeSource.fog = false
        nodeSource.lights = true
        let nodeDraw = createDrawMaterial(source: nodeSource)
        #expect(nodeDraw.colorNode != nil)
        #expect(nodeDraw.fog == false)
        #expect(nodeDraw.lights)
        #expect(nodeDraw.type == "MeshBasicNodeMaterial")

        let depth = createAlphaDepthMaterial(source: source)
        #expect(depth.colorNode == nil)
        #expect(!depth.fog)
        #expect(!depth.lights)

        let supported = MeshBasicMaterial()
        #expect(isSupportedMaterial(supported))
        supported.transparent = true
        #expect(!isSupportedMaterial(supported))
        supported.transparent = false
        supported.side = .back
        #expect(!isSupportedMaterial(supported))
        supported.side = .front
        supported.wireframe = true
        #expect(!isSupportedMaterial(supported))
        supported.wireframe = false
        supported.alphaTest = 0.5
        #expect(isSupportedMaterial(supported))
        let masked = MeshBasicNodeMaterial()
        masked.maskNode = float(1)
        #expect(isSupportedMaterial(masked))
        let visibility = VisibilityBufferDrawingPipeline()
        let box = makeBoxScene()
        let result = try visibility.render(scene: box.scene, camera: box.camera, width: 32, height: 32)
        #expect(result.width == 32)
    }

    @Test("Creates occlusion data and builds hierarchical depth")
    func occlusion() throws {
        let occlusion = createOcclusion(width: 8, height: 8)
        #expect(occlusion.width == 8)
        #expect(occlusion.height == 8)
        #expect(occlusion.target.width == 8)
        #expect(occlusion.target.height == 8)
        #expect(occlusion.target.textures.isEmpty)
        #expect(occlusion.target.depthTexture != nil)
        #expect(occlusion.depthTexture.image.width == 8)
        #expect(occlusion.depthTexture.image.height == 8)
        #expect(occlusion.scene.children.isEmpty)
        #expect(occlusion.levels.count == 3)
        #expect(occlusion.levels[0].offset == 0)
        #expect(occlusion.levels[0].width == 4)
        #expect(occlusion.levels[0].height == 4)
        #expect(occlusion.levels[1].offset == 16)
        #expect(occlusion.levels[1].width == 2)
        #expect(occlusion.levels[1].height == 2)
        #expect(occlusion.levels[2].offset == 20)
        #expect(occlusion.levels[2].width == 1)
        #expect(occlusion.levels[2].height == 1)
        #expect(occlusion.hzb.count == 21)
        #expect(occlusion.hzbLevelCount == 3)
        #expect(occlusion.hzbLevels.count == 16)
        #expect(occlusion.hzbLevels[0] == Vector4(0, 4, 4, 0))
        #expect(occlusion.hzbLevels[3] == Vector4(20, 1, 1, 0))
        #expect(occlusion.hzbSize.x == 8)
        #expect(occlusion.hzbSize.y == 8)
        #expect(occlusion.computeNodes.count == 3)
        #expect(occlusion.computeNodes[0].name == "MeshletDrawingPipeline HZB")
        #expect(occlusion.computeNodes[0].count == 16)
        #expect(occlusion.computeNodes[2].count == 1)

        var depth = [CGFloat](repeating: 0, count: 64)
        depth[0] = 0.9
        depth[17] = 0.4
        depth[63] = 0.7
        occlusion.update(fromDepth: depth)
        #expect(occlusion.hzb[0] == 0.9)
        #expect(occlusion.hzb[4] == 0.4)
        #expect(occlusion.hzb[16] == 0.9)
        #expect(occlusion.hzb[20] == 0.9)

        let odd = createOcclusion(width: 5, height: 3)
        #expect(odd.levels[0].width == 3)
        #expect(odd.levels[0].height == 2)
        #expect(odd.levels[1].width == 2)
        #expect(odd.levels[1].height == 1)
        #expect(odd.levels[2].width == 1)
        #expect(odd.levels[2].height == 1)
        var oddDepth = [CGFloat](repeating: 0, count: 15)
        oddDepth[14] = 0.8
        odd.update(fromDepth: oddDepth)
        #expect(odd.hzb[odd.levels[0].offset + 5] == 0.8)

        occlusion.dispose()
        #expect(occlusion.isDisposed)
        #expect(occlusion.hzb.isEmpty)
        occlusion.dispose()
        #expect(occlusion.isDisposed)
        occlusion.update(fromDepth: depth)
        #expect(occlusion.hzb.isEmpty)
    }

    @Test("Renders boxes with both meshlet pipelines")
    func rendering() async throws {
        let box = makeBoxScene()
        let pipeline = MeshletDrawingPipeline()
        #expect(pipeline.isMeshletDrawingPipeline)
        #expect(pipeline.lodThreshold == 1)
        #expect(pipeline.shadowLodThreshold == 1)
        #expect(pipeline.minScreenRadius == 0)
        #expect(pipeline.coarseScreenRadius == 0)
        #expect(!pipeline.debug)
        #expect(pipeline.occlusionCulling)
        #expect(!pipeline.depthPrepass)
        #expect(pipeline.info == MeshletPipelineInfo())
        #expect(pipeline.maxInstances > 0)

        let clear = Color(0, 0, 1)
        let result = try pipeline.render(
            scene: box.scene,
            camera: box.camera,
            width: 64,
            height: 64,
            clearColor: clear,
        )
        #expect(result.width == 64)
        #expect(result.height == 64)
        #expect(result.clusterCount > 0)
        #expect(result.triangleCount > 0)
        #expect(result.drawCallCount == 1)
        #expect(pipeline.info.triangles == result.triangleCount)
        let center = try #require(result.colorAt(x: 32, y: 32))
        #expect(center.r > 0.9)
        #expect(center.g < 0.05)
        #expect(center.b < 0.05)
        let centerDepth = try #require(result.depthAt(x: 32, y: 32))
        #expect(centerDepth > 0.0 && centerDepth < 1.0)
        let corner = try #require(result.colorAt(x: 0, y: 0))
        #expect(corner.b > 0.9)
        #expect(corner.r < 0.05)

        let debugPipeline = MeshletDrawingPipeline(debug: true)
        let debugResult = try debugPipeline.render(scene: box.scene, camera: box.camera, width: 64, height: 64)
        let debugCenter = try #require(debugResult.colorAt(x: 32, y: 32))
        #expect(debugCenter.r > 0.1 && debugCenter.g > 0.1 && debugCenter.b > 0.1)

        let farPipeline = MeshletDrawingPipeline(minScreenRadius: 10_000)
        let culled = try farPipeline.render(
            scene: box.scene,
            camera: box.camera,
            width: 64,
            height: 64,
            clearColor: clear,
        )
        #expect(culled.drawCallCount == 0)
        #expect(culled.clusterCount == 0)
        let culledCenter = try #require(culled.colorAt(x: 32, y: 32))
        #expect(culledCenter.b > 0.9)

        let visibility = VisibilityBufferDrawingPipeline(maxRasterSize: 64)
        let rendered = try visibility.renderVisibility(
            scene: box.scene,
            camera: box.camera,
            width: 64,
            height: 64,
            clearColor: clear,
        )
        #expect(rendered.softwareTriangleCount > 0)
        #expect(rendered.hardwareTriangleCount == 0)
        #expect(rendered.result.drawCallCount == 1)
        let visCenter = try #require(rendered.result.colorAt(x: 32, y: 32))
        #expect(visCenter.r > 0.9)
        #expect(visCenter.g < 0.05)
        #expect(visCenter.b < 0.05)
        let visDepth = try #require(rendered.result.depthAt(x: 32, y: 32))
        #expect(abs(visDepth - centerDepth) < 0.05)
        #expect(rendered.view.triangleIndex(x: 32, y: 31) != nil)
        #expect(rendered.view.instanceIndex(x: 32, y: 31) == 0)
        let visCorner = try #require(rendered.result.colorAt(x: 0, y: 0))
        #expect(visCorner.b > 0.9)

        let hardware = VisibilityBufferDrawingPipeline(maxRasterSize: 1)
        let hardwareRendered = try hardware.renderVisibility(
            scene: box.scene,
            camera: box.camera,
            width: 64,
            height: 64,
            clearColor: clear,
        )
        #expect(hardwareRendered.hardwareTriangleCount > 0)
        let hardwareCenter = try #require(hardwareRendered.result.colorAt(x: 32, y: 32))
        #expect(hardwareCenter.r > 0.9)
        #expect(hardwareCenter.b < 0.05)

        let debugVisibility = VisibilityBufferDrawingPipeline(maxRasterSize: 64, debug: true)
        let debugRendered = try debugVisibility.render(scene: box.scene, camera: box.camera, width: 64, height: 64)
        let debugVisCenter = try #require(debugRendered.colorAt(x: 32, y: 32))
        #expect(debugVisCenter.r > 0.1 && debugVisCenter.g > 0.1 && debugVisCenter.b > 0.1)

        let occluded = try visibility.renderVisibility(
            scene: box.scene,
            camera: box.camera,
            width: 64,
            height: 64,
        )
        #expect(occluded.view.occlusion != nil)
        #expect(occluded.view.occlusion?.hzb.contains(where: { $0 > 0 }) == true)

        let clusters = try pipeline.getClusters(for: box.mesh.geometry)
        let cached = try pipeline.getClusters(for: box.mesh.geometry)
        #expect(clusters === cached)
        #expect(MeshletDrawingPipeline.getQueueCapacity(objects: 4, maxChunks: 8) > 0)
        #expect(MeshletDrawingPipeline.isSupportedObject(box.mesh))
        box.mesh.visible = false
        #expect(MeshletDrawingPipeline.isSupportedObject(box.mesh) == true)

        await pipeline.prepareAsync(scene: box.scene, camera: box.camera)
        pipeline.dispose()
        visibility.dispose()
    }

    @Test("Caches attribute lookups once per name")
    func cachedAttributes() {
        var calls: [String] = []
        let cached = cacheAttributes { (name: String) -> Int in
            calls.append(name)
            return name.count
        }
        #expect(cached("position") == 8)
        #expect(cached("position") == 8)
        #expect(cached("normal") == 6)
        #expect(cached("normal") == 6)
        #expect(calls == ["position", "normal"])
        #expect(cached("uv") == 2)
        #expect(calls == ["position", "normal", "uv"])
    }
}
