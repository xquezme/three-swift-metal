---
title: "ColladaAnimationComponent"
sidebar_label: "ColladaAnimationComponent"
description: "One animation channel component with its times and values."
---

```swift title="Declaration"
public struct ColladaAnimationComponent: Sendable, Equatable
```

One animation channel component with its times and values.

## Properties

### times

```swift title="Declaration"
public var times: [CGFloat]
```

The keyframe times.

### values

```swift title="Declaration"
public var values: [CGFloat]
```

The output values.

### stride

```swift title="Declaration"
public var stride: Int
```

The number of output values per keyframe.

### arraySyntax

```swift title="Declaration"
public var arraySyntax: Bool
```

Whether the channel uses array syntax.

### indices

```swift title="Declaration"
public var indices: [Int]?
```

The selected array indices.

### interpolation

```swift title="Declaration"
public var interpolation: [String]?
```

The interpolation names.

### inTangent

```swift title="Declaration"
public var inTangent: [CGFloat]?
```

The input tangent values.

### outTangent

```swift title="Declaration"
public var outTangent: [CGFloat]?
```

The output tangent values.

### inTangentStride

```swift title="Declaration"
public var inTangentStride: Int
```

The input tangent stride.

### outTangentStride

```swift title="Declaration"
public var outTangentStride: Int
```

The output tangent stride.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

