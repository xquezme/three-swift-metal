---
title: "TSWEventDispatcher"
sidebar_label: "TSWEventDispatcher"
description: "Public class TSWEventDispatcher in ThreeObjC."
---

```swift title="Declaration"
public class TSWEventDispatcher: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### addEventListener

```swift title="Declaration"
public func addEventListener(_ type: String, listener: TSWEventListener) -> TSWEventListener
```

### addEventListener (2)

```swift title="Declaration"
public func addEventListener(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener
```

### on

```swift title="Declaration"
public func on(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener
```

### hasEventListener

```swift title="Declaration"
public func hasEventListener(_ type: String, listener: TSWEventListener) -> Bool
```

### removeEventListener

```swift title="Declaration"
public func removeEventListener(_ type: String, listener: TSWEventListener?)
```

### removeAllListeners

```swift title="Declaration"
@objc public func removeAllListeners()
```

### removeAllListeners (2)

```swift title="Declaration"
public func removeAllListeners(ofType type: String)
```

### dispatchEvent

```swift title="Declaration"
public func dispatchEvent(_ event: TSWEvent)
```

### dispatchEvent (2)

```swift title="Declaration"
public func dispatchEvent(_ type: String, details: [String: Any]) -> TSWEvent
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

