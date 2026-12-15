import Foundation
import Testing
import ThreeCodecs
import ThreeLoaders

@MainActor
@Suite("MaterialXArchive")
struct MaterialXArchiveTests {
    @Test("Reads MaterialX zip archives and resolves files")
    func archive() throws {
        var writer = ZipWriter()
        try writer.addEntry("materials/test.mtlx", Data("<materialx/>".utf8))
        try writer.addEntry("textures/albedo.png", Data([1, 2, 3, 4]))
        let zip = try writer.finalize()
        #expect(isZipBuffer(zip))
        #expect(!isZipBuffer(Data([0, 0])))
        let archive = try readMtlxArchive(zip)
        #expect(archive.mtlxPath == "materials/test.mtlx")
        #expect(archive.text == "<materialx/>")
        #expect(archive.files.count == 2)
        let resolver = createArchiveResolver(files: archive.files)
        #expect(resolver.resolve("textures/albedo.png") == Data([1, 2, 3, 4]))
        #expect(resolver.resolve("/textures/albedo.png") == Data([1, 2, 3, 4]))
        #expect(resolver.resolve("missing.png") == nil)
        resolver.dispose()

        var noMtlx = ZipWriter()
        try noMtlx.addEntry("texture.png", Data([1]))
        #expect(throws: MaterialXArchiveError.self) {
            try readMtlxArchive(try noMtlx.finalize())
        }
        var two = ZipWriter()
        try two.addEntry("a.mtlx", Data("a".utf8))
        try two.addEntry("b.mtlx", Data("b".utf8))
        #expect(throws: MaterialXArchiveError.self) {
            try readMtlxArchive(try two.finalize())
        }
        #expect(throws: MaterialXArchiveError.self) {
            try readMtlxArchive(Data([1, 2, 3]))
        }
    }
}
