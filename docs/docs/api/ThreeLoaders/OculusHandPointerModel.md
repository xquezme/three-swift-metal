---
title: "OculusHandPointerModel"
sidebar_label: "OculusHandPointerModel"
description: "An Oculus-style hand pointer model with a pinch-driven pointer cone and cursor."
---

```swift title="Declaration"
public final class OculusHandPointerModel: Object3D
```

An Oculus-style hand pointer model with a pinch-driven pointer cone and cursor.

```js
const pointer = new OculusHandPointerModel( hand, controller );
```

```swift
let pointer = OculusHandPointerModel(hand: hand, controller: controller)
```

## Initializers

### init

```swift title="Declaration"
public init(hand: WebXRControllerSpace, controller: WebXRControllerSpace)
```

Creates a hand pointer model.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty pointer model.

## Properties

### pinchMax

```swift title="Declaration"
public static let pinchMax: CGFloat = 0.05
```

### pinchThreshold

```swift title="Declaration"
public static let pinchThreshold: CGFloat = 0.02
```

### pinchMin

```swift title="Declaration"
public static let pinchMin: CGFloat = 0.01
```

### pointerAdvanceMax

```swift title="Declaration"
public static let pointerAdvanceMax: CGFloat = 0.02
```

### pointerOpacityMax

```swift title="Declaration"
public static let pointerOpacityMax: CGFloat = 1
```

### pointerOpacityMin

```swift title="Declaration"
public static let pointerOpacityMin: CGFloat = 0.4
```

### pointerFrontRadius

```swift title="Declaration"
public static let pointerFrontRadius: CGFloat = 0.002
```

### pointerRearRadius

```swift title="Declaration"
public static let pointerRearRadius: CGFloat = 0.01
```

### pointerRearRadiusMin

```swift title="Declaration"
public static let pointerRearRadiusMin: CGFloat = 0.003
```

### pointerLength

```swift title="Declaration"
public static let pointerLength: CGFloat = 0.035
```

### pointerSegments

```swift title="Declaration"
public static let pointerSegments = 16
```

### pointerRings

```swift title="Declaration"
public static let pointerRings = 12
```

### pointerHemisphereAngle

```swift title="Declaration"
public static let pointerHemisphereAngle: CGFloat = 110
```

### cursorRadius

```swift title="Declaration"
public static let cursorRadius: CGFloat = 0.02
```

### cursorMaxDistance

```swift title="Declaration"
public static let cursorMaxDistance: CGFloat = 1.5
```

### hand

```swift title="Declaration"
public let hand: WebXRControllerSpace
```

The hand controller space.

### controller

```swift title="Declaration"
public let controller: WebXRControllerSpace
```

The target-ray controller space.

### pinched

```swift title="Declaration"
public var pinched: Bool = false
```

Whether the hand is pinched.

### attached

```swift title="Declaration"
public var attached: Bool = false
```

Whether an object is attached.

### pointerGeometry

```swift title="Declaration"
public var pointerGeometry: BufferGeometry?
```

The pointer geometry.

### pointerMesh

```swift title="Declaration"
public var pointerMesh: Mesh?
```

The pointer cone mesh.

### pointerObject

```swift title="Declaration"
public var pointerObject: Object3D?
```

The pointer container.

### cursorObject

```swift title="Declaration"
public var cursorObject: Mesh?
```

The cursor sphere mesh.

### raycaster

```swift title="Declaration"
public var raycaster: Raycaster?
```

The internal raycaster.

### xrInputSource

```swift title="Declaration"
public var xrInputSource: WebXRInputSource?
```

The input source driving the hand.

## Methods

### createPointer

```swift title="Declaration"
public func createPointer()
```

Creates the pointer geometry, cone, cursor, and raycaster.

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

Updates matrices, pointer scale, opacity, and the raycaster.

### isPinched

```swift title="Declaration"
public func isPinched() -> Bool
```

Returns whether the hand is currently pinched.

### setAttached

```swift title="Declaration"
public func setAttached(_ attached: Bool)
```

Sets whether an object is attached to the pointer.

### isAttached

```swift title="Declaration"
public func isAttached() -> Bool
```

Returns whether an object is attached to the pointer.

### intersectObject

```swift title="Declaration"
public func intersectObject(_ object: Object3D, recursive: Bool = true) -> [Raycaster.Intersection]
```

Intersects the pointer ray with an object.

### intersectObjects

```swift title="Declaration"
public func intersectObjects(_ objects: [Object3D], recursive: Bool = true) -> [Raycaster.Intersection]
```

Intersects the pointer ray with objects.

### checkIntersections

```swift title="Declaration"
public func checkIntersections(_ objects: [Object3D], recursive: Bool = false)
```

Updates the cursor to the nearest intersection, or the maximum cursor distance.

### setCursor

```swift title="Declaration"
public func setCursor(_ distance: CGFloat)
```

Sets the cursor position along the pointer direction.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the pointer resources.

Defined in `Sources/ThreeLoaders/XR/OculusHandPointerModel.swift` and module `ThreeLoaders`.

