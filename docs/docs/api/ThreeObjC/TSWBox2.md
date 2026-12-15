---
title: "TSWBox2"
sidebar_label: "TSWBox2"
description: "Public class TSWBox2 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBox2: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMin:max:) public init(min: TSWVector2, max: TSWVector2)
```

## Properties

### min

```swift title="Declaration"
@objc public var min: TSWVector2
```

### max

```swift title="Declaration"
@objc public var max: TSWVector2
```

### isEmpty

```swift title="Declaration"
@objc public var isEmpty: Bool
```

## Methods

### clone

```swift title="Declaration"
@objc public func clone() -> TSWBox2
```

### center

```swift title="Declaration"
@objc(center) public func center() -> TSWVector2
```

### size

```swift title="Declaration"
@objc(size) public func size() -> TSWVector2
```

### containsPoint

```swift title="Declaration"
@objc(containsPoint:) public func containsPoint(_ point: TSWVector2) -> Bool
```

### containsBox

```swift title="Declaration"
@objc(containsBox:) public func containsBox(_ box: TSWBox2) -> Bool
```

### getParameter

```swift title="Declaration"
@objc(getParameter:target:) public func getParameter(_ point: TSWVector2, target: TSWVector2) -> TSWVector2
```

### intersectsBox

```swift title="Declaration"
@objc(intersectsBox:) public func intersectsBox(_ box: TSWBox2) -> Bool
```

### clampPoint

```swift title="Declaration"
@objc(clampPoint:target:) public func clampPoint(_ point: TSWVector2, target: TSWVector2) -> TSWVector2
```

### distanceToPoint

```swift title="Declaration"
@objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector2) -> CGFloat
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ box: TSWBox2) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

