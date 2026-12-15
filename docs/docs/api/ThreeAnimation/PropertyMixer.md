---
title: "PropertyMixer"
sidebar_label: "PropertyMixer"
description: "A buffered scene graph property that supports weighted accumulation."
---

```swift title="Declaration"
public final class PropertyMixer
```

A buffered scene graph property that supports weighted accumulation.

```js
const mixer = new THREE.PropertyMixer( binding, 'vector', 3 );
```

```swift
let mixer = PropertyMixer(binding, "vector", 3)
```

## Initializers

### init

```swift title="Declaration"
public init(_ binding: any PropertyBindingTarget, _ typeName: String, _ valueSize: Int)
```

Creates a new property mixer.

### init (2)

```swift title="Declaration"
public convenience init(
    binding: any PropertyBindingTarget,
    typeName: String,
    valueSize: Int,
)
```

Creates a new property mixer with labeled arguments.

## Properties

### binding

```swift title="Declaration"
public let binding: any PropertyBindingTarget
```

The property binding.

### valueSize

```swift title="Declaration"
public let valueSize: Int
```

The number of values per keyframe.

### buffer

```swift title="Declaration"
public var buffer: [CGFloat]
```

The working buffer.

### cumulativeWeight

```swift title="Declaration"
public var cumulativeWeight: CGFloat = 0
```

Accumulated weight of the binding.

### cumulativeWeightAdditive

```swift title="Declaration"
public var cumulativeWeightAdditive: CGFloat = 0
```

Accumulated additive weight of the binding.

### useCount

```swift title="Declaration"
public var useCount: Int = 0
```

Number of active keyframe tracks using this mixer.

### referenceCount

```swift title="Declaration"
public var referenceCount: Int = 0
```

Number of keyframe tracks referencing this mixer.

### ValueTypeName

```swift title="Declaration"
public let ValueTypeName: String
```

The keyframe track type name used for mixing.

## Methods

### accumulate

```swift title="Declaration"
public func accumulate(_ accuIndex: Int, _ weight: CGFloat)
```

Accumulates incoming values into an accumulation region.

### accumulateAdditive

```swift title="Declaration"
public func accumulateAdditive(_ weight: CGFloat)
```

Accumulates incoming values into the additive region.

### apply

```swift title="Declaration"
public func apply(_ accuIndex: Int)
```

Applies the accumulated state to the bound property when the accumulators differ.

### saveOriginalState

```swift title="Declaration"
public func saveOriginalState()
```

Stores the original property state into the buffer.

### restoreOriginalState

```swift title="Declaration"
public func restoreOriginalState()
```

Restores the original property state.

Defined in `Sources/ThreeAnimation/Mixer/PropertyMixer.swift` and module `ThreeAnimation`.

