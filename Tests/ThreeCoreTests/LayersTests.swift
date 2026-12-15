import Testing

@testable import ThreeCore

@Suite("Layers")
struct LayersTests {
    @Test("Instancing")
    func instancing() {
        let object = Layers()
        #expect(object.mask == 1)
    }

    @Test("set")
    func set() {
        var a = Layers()

        for index in 0..<31 {
            a.set(index)
            #expect(a.mask == UInt32(1) << UInt32(index))
        }
    }

    @Test("enable")
    func enable() {
        var a = Layers()

        a.set(0)
        a.enable(0)
        #expect(a.mask == 1)

        a.set(0)
        a.enable(1)
        #expect(a.mask == 3)

        a.set(1)
        a.enable(0)
        #expect(a.mask == 3)

        a.set(1)
        a.enable(1)
        #expect(a.mask == 2)
    }

    @Test("toggle")
    func toggle() {
        var a = Layers()

        a.set(0)
        a.toggle(0)
        #expect(a.mask == 0)

        a.set(0)
        a.toggle(1)
        #expect(a.mask == 3)

        a.set(1)
        a.toggle(0)
        #expect(a.mask == 3)

        a.set(1)
        a.toggle(1)
        #expect(a.mask == 0)
    }

    @Test("disable")
    func disable() {
        var a = Layers()

        a.set(0)
        a.disable(0)
        #expect(a.mask == 0)

        a.set(0)
        a.disable(1)
        #expect(a.mask == 1)

        a.set(1)
        a.disable(0)
        #expect(a.mask == 2)

        a.set(1)
        a.disable(1)
        #expect(a.mask == 0)
    }

    @Test("test")
    func test() {
        var a = Layers()
        let b = Layers()

        #expect(a.test(b))

        a.set(1)
        #expect(!a.test(b))

        var c = b
        c.toggle(1)
        #expect(a.test(c))
    }

    @Test("isEnabled")
    func isEnabled() {
        var a = Layers()

        a.enable(1)
        #expect(a.isEnabled(1))

        a.enable(2)
        #expect(a.isEnabled(2))

        a.toggle(1)
        #expect(!a.isEnabled(1))
        #expect(a.isEnabled(2))
    }

    @Test("enableAll/disableAll")
    func enableDisableAll() {
        var a = Layers()
        a.enableAll()
        #expect(a.mask == UInt32.max)
        #expect(a.isEnabled(31))

        a.disableAll()
        #expect(a.mask == 0)
        #expect(!a.isEnabled(0))
    }
}
