---
title: "TSWControls"
sidebar_label: "TSWControls"
description: "Public class TSWControls in ThreeObjC."
---

```swift title="Declaration"
public class TSWControls: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(object: TSWObject3D)
```

### init (3)

```swift title="Declaration"
public convenience init(object: TSWObject3D, domElement: AnyObject?)
```

## Properties

### object

```swift title="Declaration"
@objc public var object: TSWObject3D
```

### domElement

```swift title="Declaration"
@objc public var domElement: AnyObject?
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### state

```swift title="Declaration"
@objc public var state: Int
```

### keys

```swift title="Declaration"
@objc public var keys: [String: Any]
```

### mouseButtons

```swift title="Declaration"
@objc public var mouseButtons: TSWControlsMouseButtons
```

### touches

```swift title="Declaration"
@objc public var touches: TSWTouchButtons
```

## Methods

### connect

```swift title="Declaration"
public func connect(_ element: AnyObject)
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### update

```swift title="Declaration"
@objc public func update()
```

### update (2)

```swift title="Declaration"
public func update(delta: CGFloat)
```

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

