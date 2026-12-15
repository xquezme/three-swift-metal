---
title: "TSWTimer"
sidebar_label: "TSWTimer"
description: "Public class TSWTimer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTimer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(now: @escaping () -> CGFloat)
```

## Methods

### connect

```swift title="Declaration"
@objc public func connect()
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

### getDelta

```swift title="Declaration"
@objc public func getDelta() -> CGFloat
```

### getElapsed

```swift title="Declaration"
@objc public func getElapsed() -> CGFloat
```

### getTimescale

```swift title="Declaration"
@objc public func getTimescale() -> CGFloat
```

### setTimescale

```swift title="Declaration"
public func setTimescale(_ timescale: CGFloat) -> TSWTimer
```

### reset

```swift title="Declaration"
public func reset() -> TSWTimer
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### update

```swift title="Declaration"
public func update() -> TSWTimer
```

### update (2)

```swift title="Declaration"
public func update(timestamp: CGFloat) -> TSWTimer
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

