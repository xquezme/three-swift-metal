---
title: "TSWLightProbeGridWebGL"
sidebar_label: "TSWLightProbeGridWebGL"
description: "Public class TSWLightProbeGridWebGL in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLightProbeGridWebGL: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(width: CGFloat, height: CGFloat, depth: CGFloat, widthProbes: Int, heightProbes: Int, depthProbes: Int)
```

## Properties

### isLightProbeGrid

```swift title="Declaration"
@objc public var isLightProbeGrid: Bool
```

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

### depth

```swift title="Declaration"
@objc public var depth: CGFloat
```

### priority

```swift title="Declaration"
@objc public var priority: Int
```

### resolutionX

```swift title="Declaration"
@objc public var resolutionX: CGFloat
```

### resolutionY

```swift title="Declaration"
@objc public var resolutionY: CGFloat
```

### resolutionZ

```swift title="Declaration"
@objc public var resolutionZ: CGFloat
```

## Methods

### getProbePosition

```swift title="Declaration"
@objc(getProbePositionWithIx:iy:iz:) public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int) -> TSWVector3
```

### updateBoundingBox

```swift title="Declaration"
@objc public func updateBoundingBox()
```

### bake

```swift title="Declaration"
@objc public func bake(renderer: TSWRenderer, scene: TSWScene, options: [String: Any] = [:]) throws
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWLightProbeGridWebGL.swift` and module `ThreeObjC`.

