---
title: "Event"
sidebar_label: "Event"
description: "An event dispatched through EventDispatcher."
---

```swift title="Declaration"
public final class Event
```

An event dispatched through `EventDispatcher`.

```js
dispatcher.dispatchEvent( { type: 'start', message: 'ready' } );
```

```swift
dispatcher.dispatchEvent(Event("start", details: ["message": "ready"]))
```

## Initializers

### init

```swift title="Declaration"
public init(_ type: String, details: [String: Any] = [:])
```

## Properties

### type

```swift title="Declaration"
public let type: String
```

The event type.

### target

```swift title="Declaration"
public weak var target: EventDispatcher?
```

The dispatcher currently dispatching the event, if any.

### details

```swift title="Declaration"
public var details: [String: Any]
```

Extra event payload values.

## Methods

### value

```swift title="Declaration"
public func value<T>(_ key: String, as type: T.Type = T.self) -> T?
```

Reads an extra payload value cast to the requested type.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(key: String) -> Any?
```

Reads or writes an extra payload value by key.

Defined in `Sources/ThreeCore/Events/EventDispatcher.swift` and module `ThreeCore`.

