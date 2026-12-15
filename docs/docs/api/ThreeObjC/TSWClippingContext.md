---
title: "TSWClippingContext"
sidebar_label: "TSWClippingContext"
description: "Public class TSWClippingContext in ThreeObjC."
---

```swift title="Declaration"
public final class TSWClippingContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(parentContext: TSWClippingContext?)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### clipIntersection

```swift title="Declaration"
@objc public var clipIntersection: NSNumber?
```

### cacheKey

```swift title="Declaration"
@objc public var cacheKey: String
```

### shadowPass

```swift title="Declaration"
@objc public var shadowPass: Bool
```

### viewMatrix

```swift title="Declaration"
@objc public var viewMatrix: TSWMatrix4
```

### viewNormalMatrix

```swift title="Declaration"
@objc public var viewNormalMatrix: TSWMatrix3
```

### intersectionPlanes

```swift title="Declaration"
@objc public var intersectionPlanes: [TSWVector4]
```

### unionPlanes

```swift title="Declaration"
@objc public var unionPlanes: [TSWVector4]
```

### parentVersion

```swift title="Declaration"
@objc public var parentVersion: NSNumber?
```

### unionClippingCount

```swift title="Declaration"
@objc public var unionClippingCount: Int
```

## Methods

### projectPlanes

```swift title="Declaration"
public func projectPlanes(
    _ source: [TSWPlane],
    destination: [TSWVector4],
    offset: Int,
) -> [TSWVector4]
```

### updateGlobal

```swift title="Declaration"
public func updateGlobal(_ scene: TSWScene, camera: TSWObject3D)
```

### update

```swift title="Declaration"
public func update(_ parentContext: TSWClippingContext, _ clippingGroup: TSWClippingGroup)
```

### getGroupContext

```swift title="Declaration"
public func getGroupContext(_ clippingGroup: TSWClippingGroup) -> TSWClippingContext
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

