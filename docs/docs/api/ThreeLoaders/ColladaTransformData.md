---
title: "ColladaTransformData"
sidebar_label: "ColladaTransformData"
description: "A parsed transform value stored on a node."
---

```swift title="Declaration"
public struct ColladaTransformData: Sendable, Equatable
```

A parsed transform value stored on a node.

## Properties

### type

```swift title="Declaration"
public var type: String = ""
/// The matrix elements.
```

The transform element name.

### array

```swift title="Declaration"
public var array: [CGFloat]?
```

### x

```swift title="Declaration"
public var x: CGFloat?
```

The X translation or scale.

### y

```swift title="Declaration"
public var y: CGFloat?
```

The Y translation or scale.

### z

```swift title="Declaration"
public var z: CGFloat?
```

The Z translation or scale.

### axis

```swift title="Declaration"
public var axis: [CGFloat]?
```

The rotation axis.

### angle

```swift title="Declaration"
public var angle: CGFloat?
```

The rotation angle in degrees.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

