---
title: "EventDispatcher"
sidebar_label: "EventDispatcher"
description: "Base class for dispatching events on objects."
---

```swift title="Declaration"
open class EventDispatcher
```

Base class for dispatching events on objects.

```js
class Car extends EventDispatcher {
  start() {
    this.dispatchEvent( { type: 'start', message: 'vroom vroom!' } );
  }
}
const car = new Car();
car.addEventListener( 'start', ( event ) => console.log( event.message ) );
car.start();
```

```swift
final class Car: EventDispatcher {
    func start() {
        dispatchEvent(Event("start", details: ["message": "vroom vroom!"]))
    }
}
let car = Car()
car.addEventListener("start") { event in
    _ = event.value("message", as: String.self)
}
car.start()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### addEventListener

```swift title="Declaration"
public func addEventListener(_ type: String, _ listener: EventListener) -> EventListener
```

Adds the given listener to the given event type.

Passing an `EventListener` deduplicates by listener identity. Passing a
closure creates and returns a new listener that can be used to remove it.

### addEventListener (2)

```swift title="Declaration"
public func addEventListener(
    _ type: String,
    _ listener: @escaping (Event) -> Void,
) -> EventListener
```

Adds a closure listener and returns the listener token.

### on

```swift title="Declaration"
public func on(_ type: String, _ listener: @escaping (Event) -> Void) -> EventListener
```

Convenience alias for `addEventListener(_:_:)`.

### hasEventListener

```swift title="Declaration"
public func hasEventListener(_ type: String, _ listener: EventListener) -> Bool
```

Returns `true` if the given listener is registered for the event type.

### removeEventListener

```swift title="Declaration"
public func removeEventListener(_ type: String, _ listener: EventListener?)
```

Removes the given listener from the given event type.

### removeAllListeners

```swift title="Declaration"
public func removeAllListeners(_ type: String? = nil)
```

Removes all listeners for the given type, or for every type when `nil`.

### dispatchEvent

```swift title="Declaration"
public func dispatchEvent(_ event: Event)
```

Dispatches the given event.

### dispatchEvent (2)

```swift title="Declaration"
public func dispatchEvent(_ type: String, _ details: [String: Any] = [:]) -> Event
```

Dispatches a new event of the given type with optional details.

Defined in `Sources/ThreeCore/Events/EventDispatcher.swift` and module `ThreeCore`.

