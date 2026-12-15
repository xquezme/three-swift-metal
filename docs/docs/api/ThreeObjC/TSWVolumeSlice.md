---
title: "TSWVolumeSlice"
sidebar_label: "TSWVolumeSlice"
description: "Public class TSWVolumeSlice in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVolumeSlice: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### index

```swift title="Declaration"
@objc public var index: Int
```

### axis

```swift title="Declaration"
@objc public var axis: String
```

### mesh

```swift title="Declaration"
@objc public var mesh: TSWMesh
```

## Methods

### withIndex

```swift title="Declaration"
@objc(withIndex:) @discardableResult public func withIndex(_ index: Int) -> TSWVolumeSlice
```

### withAxis

```swift title="Declaration"
@objc(withAxis:) @discardableResult public func withAxis(_ axis: String) -> TSWVolumeSlice
```

### repaint

```swift title="Declaration"
@objc public func repaint()
```

### updateGeometry

```swift title="Declaration"
@objc public func updateGeometry()
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

