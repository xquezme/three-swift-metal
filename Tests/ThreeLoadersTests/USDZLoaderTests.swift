import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private let usdaFixture = """
    #usda 1.0
    (
        defaultPrim = "Root"
        metersPerUnit = 0.01
        upAxis = "Z"
    )

    def Xform "Root" (
        kind = "component"
    )
    {
        def Mesh "Quad" (
            prepend apiSchemas = ["MaterialBindingAPI"]
        )
        {
            float3[] extent = [(-0.5, -0.5, 0), (0.5, 0.5, 0)]
            int[] faceVertexCounts = [4]
            int[] faceVertexIndices = [0, 1, 2, 3]
            point3f[] points = [(-0.5, -0.5, 0), (0.5, -0.5, 0), (0.5, 0.5, 0), (-0.5, 0.5, 0)]
            normal3f[] normals = [(0, 0, 1), (0, 0, 1), (0, 0, 1), (0, 0, 1)] (
                interpolation = "vertex"
            )
            texCoord2f[] primvars:st = [(0, 0), (1, 0), (1, 1), (0, 1)] (
                interpolation = "vertex"
            )
            rel material:binding = </Root/Looks/RedMat>
            uniform token subdivisionScheme = "none"
        }

        def Xform "Shifted"
        {
            double3 xformOp:translate = (1, 2, 3)
            uniform token[] xformOpOrder = ["xformOp:translate"]

            def Mesh "Child"
            {
                int[] faceVertexCounts = [3]
                int[] faceVertexIndices = [0, 1, 2]
                point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
                rel material:binding = </Root/Looks/RedMat>
            }
        }

        def Scope "Looks"
        {
            def Material "RedMat"
            {
                token outputs:surface.connect = </Root/Looks/RedMat/PreviewSurface.outputs:surface>

                def Shader "PreviewSurface"
                {
                    uniform token info:id = "UsdPreviewSurface"
                    color3f inputs:diffuseColor = (0.8, 0.2, 0.1)
                    float inputs:roughness = 0.4
                    float inputs:metallic = 0.1
                    float inputs:opacity = 0.75
                    token outputs:surface
                }
            }
        }
    }
    """

private func usdaWithTexture() -> String {
    """
    #usda 1.0
    (
        defaultPrim = "Root"
        metersPerUnit = 1
        upAxis = "Y"
    )

    def Xform "Root"
    {
        def Mesh "Plane"
        {
            int[] faceVertexCounts = [4]
            int[] faceVertexIndices = [0, 1, 2, 3]
            point3f[] points = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)]
            texCoord2f[] primvars:st = [(0, 0), (1, 0), (1, 1), (0, 1)] (
                interpolation = "faceVarying"
            )
            rel material:binding = </Root/Looks/CheckerMat>
        }
        def Scope "Looks"
        {
            def Material "CheckerMat"
            {
                token outputs:surface.connect = </Root/Looks/CheckerMat/PreviewSurface.outputs:surface>
                def Shader "PreviewSurface"
                {
                    uniform token info:id = "UsdPreviewSurface"
                    color3f inputs:diffuseColor.connect = </Root/Looks/CheckerMat/Tex.outputs:rgb>
                    token outputs:surface
                }
                def Shader "Tex"
                {
                    uniform token info:id = "UsdUVTexture"
                    asset inputs:file = @textures/checker.png@
                    token outputs:rgb
                }
            }
        }
    }
    """
}

@MainActor
@Suite("USDLoader")
struct USDZLoaderTests {
    @Test("Instancing and defaults")
    func instancing() {
        let loader = USDLoader()
        let base: Loader = loader
        #expect(base === loader)
        let alias = USDZLoader()
        #expect(alias.priority == "auto")
        #expect(alias is USDLoader)
    }

    @Test("parse USDA hierarchy, geometry, transforms, and material")
    func parseUSDA() throws {
        let group = try USDLoader().parse(usdaFixture)
        #expect(group.name == "Root")
        #expect(abs(group.scale.x - 0.01) < 0.0001)
        #expect(abs(group.scale.y - 0.01) < 0.0001)
        #expect(abs(group.scale.z - 0.01) < 0.0001)
        #expect(abs(group.rotation.x - (-CGFloat.pi / 2)) < 0.0001)
        #expect(group.children.count == 1)

        let root = try #require(group.children.first)
        #expect(root.name == "Root")
        #expect(root.children.count == 3)

        let quad = try #require(group.getObjectByName("Quad") as? Mesh)
        #expect(quad.userData["usdPath"] as? String == "/Root/Quad")
        #expect(quad.userData["usdType"] as? String == "Mesh")
        let positions = try #require(quad.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        let pos = positions.array.toArray()
        #expect(pos == [-0.5, -0.5, 0, 0.5, -0.5, 0, 0.5, 0.5, 0, -0.5, -0.5, 0, 0.5, 0.5, 0, -0.5, 0.5, 0])
        let normals = try #require(quad.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(normals.array.toArray() == [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1])
        let uvs = try #require(quad.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.array.toArray() == [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1])
        #expect(quad.geometry.boundingBox != nil)
        #expect(quad.geometry.boundingSphere != nil)

        let material = try #require(quad.material as? MeshStandardMaterial)
        #expect(material.name == "RedMat")
        #expect(abs(material.color.r - 0.8) < 0.0001)
        #expect(abs(material.color.g - 0.2) < 0.0001)
        #expect(abs(material.color.b - 0.1) < 0.0001)
        #expect(abs(material.roughness - 0.4) < 0.0001)
        #expect(abs(material.metalness - 0.1) < 0.0001)
        #expect(abs(material.opacity - 0.75) < 0.0001)
        #expect(material.transparent)

        let shifted = try #require(group.getObjectByName("Shifted"))
        #expect(abs(shifted.position.x - 1) < 0.0001)
        #expect(abs(shifted.position.y - 2) < 0.0001)
        #expect(abs(shifted.position.z - 3) < 0.0001)
        let child = try #require(group.getObjectByName("Child") as? Mesh)
        let childPositions = try #require(child.geometry.getAttribute("position") as? BufferAttribute)
        #expect(childPositions.count == 3)
        let childNormals = try #require(child.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(childNormals.count == 3)
        #expect(abs(childNormals.getZ(0) - 1) < 0.001)
    }

    @Test("parse standalone geometry without materials uses display color")
    func parseDisplayColor() throws {
        let fixture = """
            #usda 1.0
            def Mesh "Tri"
            {
                int[] faceVertexCounts = [3]
                int[] faceVertexIndices = [0, 1, 2]
                point3f[] points = [(0, 0, 0), (1, 0, 0), (0, 1, 0)]
                color3f[] primvars:displayColor = [(0.25, 0.5, 0.75)] (
                    interpolation = "constant"
                )
            }
            """
        let group = try USDLoader().parse(fixture)
        let mesh = try #require(group.children.first as? Mesh)
        #expect(mesh.name == "Tri")
        let material = try #require(mesh.material as? MeshStandardMaterial)
        #expect(abs(material.color.r - 0.25) < 0.0001)
        #expect(abs(material.color.g - 0.5) < 0.0001)
        #expect(abs(material.color.b - 0.75) < 0.0001)
        let normals = try #require(mesh.geometry.getAttribute("normal") as? BufferAttribute)
        #expect(abs(normals.getZ(0) - 1) < 0.001)
    }

    @Test("parse USDZ package with texture asset")
    func parseUSDZTexture() throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let png = makeTestPNGData(width: 2, height: 2)
        let archive = makeStoredZip(entries: [
            (path: "scene.usda", data: Data(usdaWithTexture().utf8)),
            (path: "textures/checker.png", data: png),
        ])
        let group = try USDLoader().parse(archive)
        let plane = try #require(group.getObjectByName("Plane") as? Mesh)
        let positions = try #require(plane.geometry.getAttribute("position") as? BufferAttribute)
        #expect(positions.count == 6)
        let uvs = try #require(plane.geometry.getAttribute("uv") as? BufferAttribute)
        #expect(uvs.count == 6)
        let material = try #require(plane.material as? MeshStandardMaterial)
        let map = try #require(material.map)
        #expect(map.colorSpace == SRGBColorSpace)
        #expect(map.userData["usdFile"] as? String == "textures/checker.png")
        #expect(map.width == 2)
        #expect(map.height == 2)
        #expect(plane.geometry.getAttribute("normal") != nil)
    }

    @Test("USDZLoader alias parses packages")
    func usdzAlias() throws {
        let archive = makeStoredZip(entries: [
            (path: "scene.usda", data: Data(usdaFixture.utf8))
        ])
        let group = try USDZLoader().parse(archive)
        #expect(group.getObjectByName("Quad") is Mesh)
    }

    @Test("invalid inputs report typed errors")
    func invalidInputs() {
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse("not a usd file")
        }
        var usdc = Data("PXR-USDC".utf8)
        usdc.append(contentsOf: [0, 1, 2, 3])
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(usdc)
        }
        var badZip = Data([0x50, 0x4B, 0x03, 0x04])
        badZip.append(contentsOf: Array(repeating: 0, count: 32))
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(badZip)
        }
        let noLayer = makeStoredZip(entries: [
            (path: "textures/checker.png", data: makeTestPNGData())
        ])
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(noLayer)
        }
        var binaryLayer = Data("PXR-USDC".utf8)
        binaryLayer.append(contentsOf: [0, 0, 0, 0])
        let binaryArchive = makeStoredZip(entries: [
            (path: "scene.usda", data: binaryLayer)
        ])
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(binaryArchive)
        }
        let usdcArchive = makeStoredZip(entries: [
            (path: "scene.usdc", data: binaryLayer)
        ])
        #expect(throws: LoaderError.self) {
            _ = try USDLoader().parse(usdcArchive)
        }
    }

    @Test("parse through untyped entry point")
    func untypedParse() {
        let base: Loader = USDLoader()
        #expect(base.parse(Data(usdaFixture.utf8)) is Group)
        #expect(base.parse(usdaFixture) is Group)
        #expect(base.parse(42) == nil)
    }

    @Test("load asynchronously")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let archive = makeStoredZip(entries: [
            (path: "scene.usda", data: Data(usdaFixture.utf8))
        ])
        let url = try writeTemporaryFile(name: "model.usdz", data: archive, in: directory)
        let group = try await USDLoader().loadAsync(url.path)
        #expect(group.getObjectByName("Quad") is Mesh)
        let untyped = try await USDLoader().loadAsync(url.path, nil) as? Group
        #expect(untyped?.getObjectByName("Quad") is Mesh)
        let callback = try await awaitLoaderCallback {
            (onLoad: @escaping (Group) -> Void, onError: @escaping (Error) -> Void) in
            USDLoader().load(url.path, onLoad, nil, onError)
        }
        #expect(callback.getObjectByName("Quad") is Mesh)
    }

    @Test("load malformed file reports error")
    func loadMalformed() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.usdz", data: Data("broken".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await USDLoader().loadAsync(url.path)
        }
    }
}
