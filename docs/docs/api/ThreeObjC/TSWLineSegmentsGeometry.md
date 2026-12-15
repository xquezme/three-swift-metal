---
title: "TSWLineSegmentsGeometry"
sidebar_label: "TSWLineSegmentsGeometry"
description: "Public class TSWLineSegmentsGeometry in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLineSegmentsGeometry: TSWGeometry
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### setPositions

```swift title="Declaration"
@discardableResult @objc(setPositions:) public func setPositions(_ array: [CGFloat]) -> TSWLineSegmentsGeometry
```

### setColors

```swift title="Declaration"
@discardableResult @objc(setColors:) public func setColors(_ array: [CGFloat]) -> TSWLineSegmentsGeometry
```

### fromWireframeGeometry

```swift title="Declaration"
@discardableResult @objc public func fromWireframeGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry
```

### fromEdgesGeometry

```swift title="Declaration"
@discardableResult @objc public func fromEdgesGeometry(_ geometry: TSWGeometry) -> TSWLineSegmentsGeometry
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometry.swift` and module `ThreeObjC`.

