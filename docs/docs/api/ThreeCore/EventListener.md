---
title: "EventListener"
sidebar_label: "EventListener"
description: "A listener registered with an EventDispatcher."
---

```swift title="Declaration"
public final class EventListener
```

A listener registered with an `EventDispatcher`.

```js
const listener = ( event ) => console.log( event.type );
dispatcher.addEventListener( 'start', listener );
```

```swift
let listener = EventListener { event in print(event.type) }
dispatcher.addEventListener("start", listener)
```

## Initializers

### init

```swift title="Declaration"
public init(_ handler: @escaping (Event) -> Void)
```

## Methods

### callAsFunction

```swift title="Declaration"
public func callAsFunction(_ event: Event)
```

Defined in `Sources/ThreeCore/Events/EventDispatcher.swift` and module `ThreeCore`.

