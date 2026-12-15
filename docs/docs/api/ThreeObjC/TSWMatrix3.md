---
title: "TSWMatrix3"
sidebar_label: "TSWMatrix3"
description: "Public class TSWMatrix3 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMatrix3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### elements

```swift title="Declaration"
@objc public var elements: [NSNumber]
```

## Methods

### identity

```swift title="Declaration"
@objc(identity) public func identity() -> TSWMatrix3
```

### setElements

```swift title="Declaration"
@objc(setElements:) public func setElements(_ elements: [CGFloat])
```

### determinant

```swift title="Declaration"
@objc public func determinant() -> CGFloat
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWMatrix3
```

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ other: TSWMatrix3) -> Bool
```

### toArray

```swift title="Declaration"
@objc public func toArray() -> [NSNumber]
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

