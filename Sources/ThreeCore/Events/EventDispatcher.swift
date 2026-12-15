import Foundation

/// An event dispatched through `EventDispatcher`.
///
/// ```js
/// dispatcher.dispatchEvent( { type: 'start', message: 'ready' } );
/// ```
///
/// ```swift
/// dispatcher.dispatchEvent(Event("start", details: ["message": "ready"]))
/// ```
@MainActor
public final class Event {
    /// The event type.
    public let type: String

    /// The dispatcher currently dispatching the event, if any.
    public weak var target: EventDispatcher?

    /// Extra event payload values.
    public var details: [String: Any]

    public init(_ type: String, details: [String: Any] = [:]) {
        self.type = type
        self.details = details
    }

    /// Reads or writes an extra payload value by key.
    public subscript(key: String) -> Any? {
        get { details[key] }
        set { details[key] = newValue }
    }

    /// Reads an extra payload value cast to the requested type.
    public func value<T>(_ key: String, as type: T.Type = T.self) -> T? {
        details[key] as? T
    }
}

/// A listener registered with an `EventDispatcher`.
///
/// ```js
/// const listener = ( event ) => console.log( event.type );
/// dispatcher.addEventListener( 'start', listener );
/// ```
///
/// ```swift
/// let listener = EventListener { event in print(event.type) }
/// dispatcher.addEventListener("start", listener)
/// ```
@MainActor
public final class EventListener {
    private let handler: (Event) -> Void

    public init(_ handler: @escaping (Event) -> Void) {
        self.handler = handler
    }

    public func callAsFunction(_ event: Event) {
        handler(event)
    }
}

/// Base class for dispatching events on objects.
///
/// ```js
/// class Car extends EventDispatcher {
///   start() {
///     this.dispatchEvent( { type: 'start', message: 'vroom vroom!' } );
///   }
/// }
/// const car = new Car();
/// car.addEventListener( 'start', ( event ) => console.log( event.message ) );
/// car.start();
/// ```
///
/// ```swift
/// final class Car: EventDispatcher {
///     func start() {
///         dispatchEvent(Event("start", details: ["message": "vroom vroom!"]))
///     }
/// }
/// let car = Car()
/// car.addEventListener("start") { event in
///     _ = event.value("message", as: String.self)
/// }
/// car.start()
/// ```
@MainActor
open class EventDispatcher {
    var _listeners: [String: [EventListener]]?

    public init() {}

    /// Adds the given listener to the given event type.
    ///
    /// Passing an `EventListener` deduplicates by listener identity. Passing a
    /// closure creates and returns a new listener that can be used to remove it.
    @discardableResult
    public func addEventListener(_ type: String, _ listener: EventListener) -> EventListener {
        if _listeners == nil {
            _listeners = [:]
        }
        var listeners = _listeners?[type] ?? []
        if !listeners.contains(where: { $0 === listener }) {
            listeners.append(listener)
        }
        _listeners?[type] = listeners
        return listener
    }

    /// Adds a closure listener and returns the listener token.
    @discardableResult
    public func addEventListener(
        _ type: String,
        _ listener: @escaping (Event) -> Void,
    ) -> EventListener {
        addEventListener(type, EventListener(listener))
    }

    /// Convenience alias for `addEventListener(_:_:)`.
    @discardableResult
    public func on(_ type: String, _ listener: @escaping (Event) -> Void) -> EventListener {
        addEventListener(type, listener)
    }

    /// Returns `true` if the given listener is registered for the event type.
    public func hasEventListener(_ type: String, _ listener: EventListener) -> Bool {
        guard let listeners = _listeners?[type] else { return false }
        return listeners.contains(where: { $0 === listener })
    }

    /// Removes the given listener from the given event type.
    public func removeEventListener(_ type: String, _ listener: EventListener?) {
        guard let listener, let listeners = _listeners?[type] else { return }
        if let index = listeners.firstIndex(where: { $0 === listener }) {
            var updated = listeners
            updated.remove(at: index)
            _listeners?[type] = updated
        }
    }

    /// Removes all listeners for the given type, or for every type when `nil`.
    public func removeAllListeners(_ type: String? = nil) {
        if let type {
            _listeners?[type] = []
        } else {
            _listeners = nil
        }
    }

    /// Dispatches the given event.
    public func dispatchEvent(_ event: Event) {
        guard let listeners = _listeners?[event.type] else { return }
        event.target = self
        let snapshot = listeners
        for listener in snapshot {
            listener(event)
        }
        event.target = nil
    }

    /// Dispatches a new event of the given type with optional details.
    @discardableResult
    public func dispatchEvent(_ type: String, _ details: [String: Any] = [:]) -> Event {
        let event = Event(type, details: details)
        dispatchEvent(event)
        return event
    }
}
