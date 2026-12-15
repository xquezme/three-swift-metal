---
title: "NodeBuiltinUniforms"
sidebar_label: "NodeBuiltinUniforms"
description: "Built-in matrix and camera values supplied by the renderer."
---

```swift title="Declaration"
public struct NodeBuiltinUniforms: Sendable
```

Built-in matrix and camera values supplied by the renderer.

## Initializers

### init

```swift title="Declaration"
public init(
    modelMatrix: Matrix4? = nil,
    modelViewMatrix: Matrix4? = nil,
    projectionMatrix: Matrix4? = nil,
    viewMatrix: Matrix4? = nil,
    normalMatrix: Matrix3? = nil,
    cameraPosition: Vector3? = nil,
)
```

Creates built-in uniform values.

## Properties

### modelMatrix

```swift title="Declaration"
public var modelMatrix: Matrix4
```

The object world matrix.

### modelViewMatrix

```swift title="Declaration"
public var modelViewMatrix: Matrix4
```

The object view matrix.

### projectionMatrix

```swift title="Declaration"
public var projectionMatrix: Matrix4
```

The camera projection matrix.

### viewMatrix

```swift title="Declaration"
public var viewMatrix: Matrix4
```

The camera view matrix.

### normalMatrix

```swift title="Declaration"
public var normalMatrix: Matrix3
```

The normal matrix in view space.

### cameraPosition

```swift title="Declaration"
public var cameraPosition: Vector3
```

The camera world position.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

