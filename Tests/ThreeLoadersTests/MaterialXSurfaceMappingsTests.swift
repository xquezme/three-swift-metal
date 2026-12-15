import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MaterialXSurfaceMappings")
struct MaterialXSurfaceMappingsTests {
    @Test("Exposes surface mapper registry and supported categories")
    func mappings() {
        let categories = getSupportedSurfaceCategories()
        #expect(categories.contains("standard_surface"))
        #expect(categories.contains("gltf_pbr"))
        #expect(categories.contains("open_pbr_surface"))
        #expect(getSurfaceMapper("standard_surface") != nil)
        #expect(MaterialXSurfaceMappings["standard_surface"] != nil)
        #expect(surfaceMapperRegistry.count >= 3)
        #expect(mappedStandardSurfaceInputs.contains("base_color"))
    }
}
