---
title: "TSWLineSegments2"
sidebar_label: "TSWLineSegments2"
description: "Public class TSWLineSegments2 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLineSegments2: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMaterial:) public init(material: TSWLineMaterial)
```

## Properties

### isLineSegments2

```swift title="Declaration"
@objc public var isLineSegments2: Bool
```

### lineDistances

```swift title="Declaration"
@objc public var lineDistances: [CGFloat]
```

## Methods

### setPositions

```swift title="Declaration"
@objc(setPositions:) public func setPositions(_ positions: [CGFloat])
```

### setColors

```swift title="Declaration"
@objc(setColors:) public func setColors(_ colors: [CGFloat])
```

### computeLineDistances

```swift title="Declaration"
@objc public func computeLineDistances()
```

Defined in `Sources/ThreeObjC/Geometry/TSWFatLineObjects.swift` and module `ThreeObjC`.

