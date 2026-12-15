import Testing
import ThreeMacros

private struct Box {
    var wrapped: Int = 0
}

@ThreeMemberwiseInit
private struct MarkerSample {
    @ThreeInit(type: "Box", default: Box(), transform: "wrapped")
    var value: Int = 0
    @ThreeInit(skip: true)
    var skipped: Int = 5
}

@ThreeMemberwiseInit
private struct LiteralDefaultSample {
    @ThreeInit(default: [])
    var values: [Int]
    @ThreeInit(default: "LINEAR")
    var label: String
}

@ThreeMemberwiseInit(optionalsDefaultNil: true)
private struct OptionalSample {
    var name: String?
    var count: Int = 2
}

@Test("Memberwise init macro expands in a real compiler pass")
func memberwiseInitIntegration() {
    let sample = MarkerSample(value: Box(wrapped: 7))
    #expect(sample.value == 7)
    #expect(sample.skipped == 5)
    let optional = OptionalSample()
    #expect(optional.name == nil)
    #expect(optional.count == 2)
    let named = OptionalSample(name: "ok", count: 3)
    #expect(named.name == "ok")
    #expect(named.count == 3)
    let literals = LiteralDefaultSample()
    #expect(literals.values.isEmpty)
    #expect(literals.label == "LINEAR")
}

private class DefaultInitBase {
    var type = ""
    required init() {}
}

@ThreeDefaultInit("SampleNode")
private class SampleNode: DefaultInitBase {}

@Test("Default init macro expands in a real compiler pass")
func defaultInitIntegration() {
    let node = SampleNode()
    #expect(node.type == "SampleNode")
}
