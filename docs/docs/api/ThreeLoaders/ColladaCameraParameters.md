---
title: "ColladaCameraParameters"
sidebar_label: "ColladaCameraParameters"
description: "Parsed camera projection parameters."
---

```swift title="Declaration"
public struct ColladaCameraParameters: Sendable, Equatable
```

Parsed camera projection parameters.

## Properties

### xfov

```swift title="Declaration"
public var xfov: CGFloat?
```

The horizontal field of view.

### yfov

```swift title="Declaration"
public var yfov: CGFloat?
```

The vertical field of view.

### xmag

```swift title="Declaration"
public var xmag: CGFloat?
```

The horizontal magnification.

### ymag

```swift title="Declaration"
public var ymag: CGFloat?
```

The vertical magnification.

### znear

```swift title="Declaration"
public var znear: CGFloat?
```

The near clip plane.

### zfar

```swift title="Declaration"
public var zfar: CGFloat?
```

The far clip plane.

### aspectRatio

```swift title="Declaration"
public var aspectRatio: CGFloat?
```

The aspect ratio.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

