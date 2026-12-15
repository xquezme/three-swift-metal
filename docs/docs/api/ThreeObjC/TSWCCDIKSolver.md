---
title: "TSWCCDIKSolver"
sidebar_label: "TSWCCDIKSolver"
description: "Public class TSWCCDIKSolver in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCCDIKSolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(mesh: TSWSkinnedMesh, iks: [TSWCCDIKIK])
```

### init (2)

```swift title="Declaration"
public convenience init(mesh: TSWSkinnedMesh)
```

## Properties

### mesh

```swift title="Declaration"
@objc public var mesh: TSWSkinnedMesh
```

### iks

```swift title="Declaration"
@objc public var iks: [TSWCCDIKIK]
```

## Methods

### update

```swift title="Declaration"
@objc public func update()
```

### update (2)

```swift title="Declaration"
public func update(globalBlendFactor: CGFloat)
```

### updateOne

```swift title="Declaration"
public func updateOne(_ ik: TSWCCDIKIK, overrideBlend: CGFloat)
```

### createHelper

```swift title="Declaration"
public func createHelper(_ sphereSize: CGFloat) -> TSWCCDIKHelper
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimation.swift` and module `ThreeObjC`.

