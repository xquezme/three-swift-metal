---
title: "TSWMetalModifiers"
sidebar_label: "TSWMetalModifiers"
description: "Public class TSWMetalModifiers in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalModifiers: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(rawValue: Int)
```

## Properties

### rawValue

```swift title="Declaration"
@objc public var rawValue: Int
```

### isEmpty

```swift title="Declaration"
@objc public var isEmpty: Bool
```

### shift

```swift title="Declaration"
@objc public static var shift: TSWMetalModifiers
```

### control

```swift title="Declaration"
@objc public static var control: TSWMetalModifiers
```

### option

```swift title="Declaration"
@objc public static var option: TSWMetalModifiers
```

### command

```swift title="Declaration"
@objc public static var command: TSWMetalModifiers
```

### capsLock

```swift title="Declaration"
@objc public static var capsLock: TSWMetalModifiers
```

### function

```swift title="Declaration"
@objc public static var function: TSWMetalModifiers
```

## Methods

### contains

```swift title="Declaration"
public func contains(_ other: TSWMetalModifiers) -> Bool
```

### union

```swift title="Declaration"
public func union(_ other: TSWMetalModifiers) -> TSWMetalModifiers
```

### intersection

```swift title="Declaration"
public func intersection(_ other: TSWMetalModifiers) -> TSWMetalModifiers
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

