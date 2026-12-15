---
title: "WebGLNodeLightInfo"
sidebar_label: "WebGLNodeLightInfo"
description: "A light description extracted from an Object3D light."
---

```swift title="Declaration"
public final class WebGLNodeLightInfo
```

A light description extracted from an `Object3D` light.

## Nested Types

### Kind

```swift title="Declaration"
public enum Kind: String, Sendable, CaseIterable
```

The supported light kinds.

#### Enumeration Cases

##### ambient

```swift title="Declaration"
case ambient
```

##### directional

```swift title="Declaration"
case directional
```

##### point

```swift title="Declaration"
case point
```

##### spot

```swift title="Declaration"
case spot
```

##### hemisphere

```swift title="Declaration"
case hemisphere
```

##### lightProbe

```swift title="Declaration"
case lightProbe
```

##### rectArea

```swift title="Declaration"
case rectArea
```

##### unknown

```swift title="Declaration"
case unknown
```

## Initializers

### init

```swift title="Declaration"
public init?(object: Object3D)
```

Creates a light description from a scene light object.

## Properties

### kind

```swift title="Declaration"
public let kind: Kind
```

The light kind.

### object

```swift title="Declaration"
public let object: Object3D
```

The source light object.

### uuid

```swift title="Declaration"
public let uuid: String
```

The light UUID.

### color

```swift title="Declaration"
public var color: Color
```

The light color.

### groundColor

```swift title="Declaration"
public var groundColor: Color
```

The hemisphere ground color.

### intensity

```swift title="Declaration"
public var intensity: CGFloat
```

The light intensity.

### position

```swift title="Declaration"
public var position: Vector3
```

The light world position.

### direction

```swift title="Declaration"
public var direction: Vector3
```

The light direction in world space.

### distance

```swift title="Declaration"
public var distance: CGFloat
```

The point or spot range.

### decay

```swift title="Declaration"
public var decay: CGFloat
```

The point or spot decay.

### angle

```swift title="Declaration"
public var angle: CGFloat
```

The spot cone angle.

### penumbra

```swift title="Declaration"
public var penumbra: CGFloat
```

The spot penumbra.

### castShadow

```swift title="Declaration"
public var castShadow: Bool
```

Whether the light casts shadows.

### shadowNode

```swift title="Declaration"
public var shadowNode: WebGLNodeShadowNode?
```

The shadow node for this light, when present.

## Methods

### refresh

```swift title="Declaration"
public func refresh()
```

Refreshes values from the light object.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

