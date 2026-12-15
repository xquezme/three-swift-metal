import Testing

@testable import ThreeCore

@MainActor
@Suite("EventDispatcher")
struct EventDispatcherTests {
    @Test("Instancing")
    func instancing() {
        let object = EventDispatcher()
        #expect(object._listeners == nil)
    }

    @Test("addEventListener")
    func addEventListener() {
        let eventDispatcher = EventDispatcher()
        let listener = EventListener { _ in }

        eventDispatcher.addEventListener("anyType", listener)

        #expect(eventDispatcher._listeners?["anyType"]?.count == 1)
        #expect(eventDispatcher._listeners?["anyType"]?[0] === listener)

        eventDispatcher.addEventListener("anyType", listener)

        #expect(eventDispatcher._listeners?["anyType"]?.count == 1)
        #expect(eventDispatcher._listeners?["anyType"]?[0] === listener)
    }

    @Test("hasEventListener")
    func hasEventListener() {
        let eventDispatcher = EventDispatcher()
        let listener = EventListener { _ in }
        eventDispatcher.addEventListener("anyType", listener)

        #expect(eventDispatcher.hasEventListener("anyType", listener))
        #expect(!eventDispatcher.hasEventListener("anotherType", listener))
    }

    @Test("removeEventListener")
    func removeEventListener() {
        let eventDispatcher = EventDispatcher()
        let listener = EventListener { _ in }

        #expect(eventDispatcher._listeners == nil)

        eventDispatcher.addEventListener("anyType", listener)
        #expect(eventDispatcher._listeners?.count == 1 && eventDispatcher._listeners?["anyType"]?.count == 1)

        eventDispatcher.removeEventListener("anyType", listener)
        #expect(eventDispatcher._listeners?["anyType"]?.count == 0)

        eventDispatcher.removeEventListener("unknownType", listener)
        #expect(eventDispatcher._listeners?["unknownType"] == nil)

        eventDispatcher.removeEventListener("anyType", nil)
        #expect(eventDispatcher._listeners?["anyType"]?.count == 0)
    }

    @Test("dispatchEvent")
    func dispatchEvent() {
        let eventDispatcher = EventDispatcher()
        var callCount = 0
        let listener = EventListener { _ in callCount += 1 }

        eventDispatcher.addEventListener("anyType", listener)
        #expect(callCount == 0)

        eventDispatcher.dispatchEvent(Event("anyType"))
        #expect(callCount == 1)

        eventDispatcher.dispatchEvent(Event("anyType"))
        #expect(callCount == 2)
    }

    @Test("closure listener returns token")
    func closureListenerToken() {
        let eventDispatcher = EventDispatcher()
        var messages: [String] = []
        let token = eventDispatcher.addEventListener("start") { event in
            messages.append(event.value("message", as: String.self) ?? "")
            #expect(event.target === eventDispatcher)
        }

        #expect(eventDispatcher.hasEventListener("start", token))
        eventDispatcher.dispatchEvent("start", ["message": "vroom vroom"])
        #expect(messages == ["vroom vroom"])

        eventDispatcher.removeEventListener("start", token)
        #expect(!eventDispatcher.hasEventListener("start", token))
    }

    @Test("listener removal during dispatch")
    func removalDuringDispatch() {
        let eventDispatcher = EventDispatcher()
        var secondCalls = 0
        var token: EventListener?
        let first = EventDispatcher.__makeListener { _ in
            if let token {
                eventDispatcher.removeEventListener("tick", token)
            }
        }
        token = eventDispatcher.addEventListener("tick", { _ in secondCalls += 1 })
        eventDispatcher.addEventListener("tick", first)

        eventDispatcher.dispatchEvent("tick")
        #expect(secondCalls == 1)
        eventDispatcher.dispatchEvent("tick")
        #expect(secondCalls == 1)
    }

    @Test("removeAllListeners")
    func removeAllListeners() {
        let eventDispatcher = EventDispatcher()
        var count = 0
        eventDispatcher.addEventListener("a") { _ in count += 1 }
        eventDispatcher.addEventListener("b") { _ in count += 1 }

        eventDispatcher.removeAllListeners("a")
        eventDispatcher.dispatchEvent("a")
        #expect(count == 0)
        eventDispatcher.dispatchEvent("b")
        #expect(count == 1)

        eventDispatcher.removeAllListeners()
        eventDispatcher.dispatchEvent("b")
        #expect(count == 1)
    }
}

extension EventDispatcher {
    fileprivate static func __makeListener(_ body: @escaping (Event) -> Void) -> EventListener {
        EventListener(body)
    }
}
