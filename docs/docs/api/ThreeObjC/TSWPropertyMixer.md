---
title: "TSWPropertyMixer"
sidebar_label: "TSWPropertyMixer"
description: "Public class TSWPropertyMixer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPropertyMixer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(binding: TSWPropertyBinding, typeName: String, valueSize: Int)
```

## Properties

### valueSize

```swift title="Declaration"
@objc public var valueSize: Int
```

### buffer

```swift title="Declaration"
@objc public var buffer: [CGFloat]
```

### cumulativeWeight

```swift title="Declaration"
@objc public var cumulativeWeight: CGFloat
```

### cumulativeWeightAdditive

```swift title="Declaration"
@objc public var cumulativeWeightAdditive: CGFloat
```

### useCount

```swift title="Declaration"
@objc public var useCount: Int
```

### referenceCount

```swift title="Declaration"
@objc public var referenceCount: Int
```

### valueTypeName

```swift title="Declaration"
@objc public var valueTypeName: String
```

## Methods

### accumulate

```swift title="Declaration"
public func accumulate(_ accuIndex: Int, _ weight: CGFloat)
```

### accumulateAdditive

```swift title="Declaration"
public func accumulateAdditive(_ weight: CGFloat)
```

### apply

```swift title="Declaration"
public func apply(_ accuIndex: Int)
```

### saveOriginalState

```swift title="Declaration"
@objc public func saveOriginalState()
```

### restoreOriginalState

```swift title="Declaration"
@objc public func restoreOriginalState()
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

