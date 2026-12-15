---
title: "ClippingContext"
sidebar_label: "ClippingContext"
description: "Tracks union and intersection clipping planes for a scene and its clipping groups."
---

```swift title="Declaration"
public final class ClippingContext
```

Tracks union and intersection clipping planes for a scene and its clipping groups.

```js
const context = new ClippingContext();
context.updateGlobal( scene, camera );
```

```swift
let context = ClippingContext()
context.updateGlobal(scene, camera)
```

## Initializers

### init

```swift title="Declaration"
public init(parentContext: ClippingContext? = nil)
```

Creates a clipping context.

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The context identifier.

### version

```swift title="Declaration"
public var version = 0
```

The context version. It increases when the plane layout changes.

### clipIntersection

```swift title="Declaration"
public var clipIntersection: Bool?
```

Whether clipping uses the intersection of the planes instead of their union.

### cacheKey

```swift title="Declaration"
public var cacheKey = ""
/// Whether the shadow pass is active.
```

A cache key for the current plane layout.

### shadowPass

```swift title="Declaration"
public var shadowPass = false
```

### viewMatrix

```swift title="Declaration"
public var viewMatrix = Matrix4()
```

The view matrix used to project clipping planes.

### viewNormalMatrix

```swift title="Declaration"
public var viewNormalMatrix = Matrix3()
```

The normal matrix used to project clipping planes.

### intersectionPlanes

```swift title="Declaration"
public var intersectionPlanes: [Vector4] = []
```

The intersection planes.

### unionPlanes

```swift title="Declaration"
public var unionPlanes: [Vector4] = []
```

The union planes.

### parentVersion

```swift title="Declaration"
public var parentVersion: Int?
```

The parent context version used for the last update.

### unionClippingCount

```swift title="Declaration"
public var unionClippingCount: Int
```

The number of union clipping planes.

## Methods

### projectPlanes

```swift title="Declaration"
public func projectPlanes(_ source: [Plane], _ destination: inout [Vector4], _ offset: Int)
```

Projects source clipping planes into destination vectors.

### updateGlobal

```swift title="Declaration"
public func updateGlobal(_ scene: Scene, _ camera: Camera)
```

Updates the view matrix from the scene and camera.

### update

```swift title="Declaration"
public func update(_ parentContext: ClippingContext, _ clippingGroup: ClippingGroup)
```

Updates this context from a parent context and a clipping group.

### getGroupContext

```swift title="Declaration"
public func getGroupContext(_ clippingGroup: ClippingGroup) -> ClippingContext
```

Returns the context for a clipping group.

Defined in `Sources/ThreeRenderMetal/Scene/ClippingContext.swift` and module `ThreeRenderMetal`.

