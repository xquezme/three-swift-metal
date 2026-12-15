import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeRenderMetal

@MainActor
@Suite("GPUComputationRenderer")
struct GPUComputationRendererTests {
    @Test("Creates variables, ping-pong targets, and computes")
    func gpu() throws {
        let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
        let gpu = GPUComputationRenderer(sizeX: 8, sizeY: 4, renderer: renderer)
        #expect(gpu.sizeX == 8 && gpu.sizeY == 4)
        #expect(gpu.currentTextureIndex == 0)
        let texture = gpu.createTexture()
        #expect(texture.image?.size.width == 8)
        #expect(texture.image?.size.height == 4)
        let variable = gpu.addVariable("position", "void main() {}", texture)
        #expect(gpu.variables.count == 1)
        #expect(variable.name == "position")
        #expect(variable.material != nil)
        gpu.setVariableDependencies(variable, [variable])
        #expect(variable.dependencies.count == 1)
        #expect(gpu.initialize() == nil)
        #expect(gpu.getCurrentRenderTarget(variable) != nil)
        #expect(gpu.getAlternateRenderTarget(variable) != nil)
        gpu.compute()
        #expect(gpu.currentTextureIndex == 1)
        gpu.setDataType(HalfFloatType)
        #expect(gpu.dataType == HalfFloatType)
        #expect(gpu.addResolutionDefine("x").contains("resolution"))
        gpu.dispose()
        #expect(gpu.variables.isEmpty)
    }
}
