import Foundation
import Testing
import ThreeLoaders
import ThreeNodes

@MainActor
@Suite("BitonicFunctionsAndDracoConfig")
struct BitonicFunctionsAndDracoConfigTests {
    @Test("Bitonic index helpers expose typed function nodes")
    func bitonicHelpers() {
        #expect(getBitonicFlipIndices.name == "getBitonicFlipIndices")
        #expect(getBitonicFlipIndices.returnType == "uvec2")
        #expect(getBitonicFlipIndices.inputs.map(\.name) == ["index", "blockHeight"])
        #expect(getBitonicFlipIndices.inputs.map(\.type) == ["uint", "uint"])
        #expect(getBitonicDisperseIndices.name == "getBitonicDisperseIndices")
        #expect(getBitonicDisperseIndices.returnType == "uvec2")
        #expect(getBitonicDisperseIndices.inputs.map(\.name) == ["index", "swapSpan"])
        let call = getBitonicDisperseIndices.call(uint(0), uint(2))
        #expect(call.functionNode === getBitonicDisperseIndices)
        #expect(call.arguments.count == 2)
    }

    @Test("Draco glTF asset configuration preserves relative paths")
    func dracoConfig() {
        #expect(DRACO_GLTF_CONFIG["js"] == "../libs/draco/gltf/draco_wasm_wrapper.js")
        #expect(DRACO_GLTF_CONFIG["wasm"] == "../libs/draco/gltf/draco_decoder.wasm")
    }
}
