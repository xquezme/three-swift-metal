import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXLog")
struct MaterialXLogTests {
    @Test("Collects errors and warnings")
    func log() {
        #expect(MaterialXLogCodes.missingMaterial.label == "missing-material")
        #expect(MaterialXLogCodes.missingMaterial.severity == "error")
        #expect(MaterialXLogCodes.textureLoadFailed.severity == "warning")
        let log = MaterialXLog()
        log.add(MaterialXLogCodes.missingMaterial, message: "Missing material", nodeName: "surf1")
        log.add(MaterialXLogCodes.textureLoadFailed, message: "Texture failed")
        #expect(log.entries.count == 2)
        #expect(log.errors.count == 1)
        #expect(log.errors.first?.nodeName == "surf1")
        #expect(log.warnings.count == 1)
        #expect(log.warnings.first?.code == "texture-load-failed")
        log.add(codeName: "TYPE_MISMATCH", message: "Wrong type")
        #expect(log.errors.count == 2)
    }
}
