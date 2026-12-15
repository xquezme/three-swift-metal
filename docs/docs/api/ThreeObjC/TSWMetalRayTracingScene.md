---
title: "TSWMetalRayTracingScene"
sidebar_label: "TSWMetalRayTracingScene"
description: "Public class TSWMetalRayTracingScene in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalRayTracingScene: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(device: (any MTLDevice)?, commandQueue: (any MTLCommandQueue)?) throws
```

### init (2)

```swift title="Declaration"
public convenience init(renderer: TSWRenderer) throws
```

## Properties

### device

```swift title="Declaration"
@objc public var device: any MTLDevice
```

### commandQueue

```swift title="Declaration"
@objc public var commandQueue: any MTLCommandQueue
```

### isBuilt

```swift title="Declaration"
@objc public var isBuilt: Bool
```

### instanceCount

```swift title="Declaration"
@objc public var instanceCount: Int
```

### geometryCount

```swift title="Declaration"
@objc public var geometryCount: Int
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

## Methods

### build

```swift title="Declaration"
public func build(from scene: TSWScene) throws
```

### build (2)

```swift title="Declaration"
public func build(geometries: [TSWGeometry], instances: [TSWMetalRayTracingInstance]) throws
```

### mesh

```swift title="Declaration"
public func mesh(atInstance index: Int) -> TSWMesh?
```

### geometry

```swift title="Declaration"
public func geometry(atInstance index: Int) -> TSWBufferGeometry?
```

### trace

```swift title="Declaration"
public func trace(_ rays: [TSWMetalRayTracingRay], completion: @escaping (NSArray?, NSError?) -> Void)
```

### trace (2)

```swift title="Declaration"
public func trace(_ ray: TSWMetalRayTracingRay, completion: @escaping (TSWMetalRayTracingHit?, NSError?) -> Void)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

