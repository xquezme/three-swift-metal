---
title: "WebGLNodeFogNode"
sidebar_label: "WebGLNodeFogNode"
description: "Fog metadata extracted from a scene fog object."
---

```swift title="Declaration"
public final class WebGLNodeFogNode: Node
```

Fog metadata extracted from a scene fog object.

## Nested Types

### Kind

```swift title="Declaration"
public enum Kind: String, Sendable, CaseIterable
```

The fog model.

#### Enumeration Cases

##### linear

```swift title="Declaration"
case linear
```

Linear near/far fog.

##### exp2

```swift title="Declaration"
case exp2
```

Exponential squared density fog.

## Initializers

### init

```swift title="Declaration"
public init(kind: Kind, color: Color, near: CGFloat, far: CGFloat, density: CGFloat)
```

Creates a fog node.

## Properties

### kind

```swift title="Declaration"
public let kind: Kind
```

The fog model.

### colorUniform

```swift title="Declaration"
public let colorUniform: UniformNode
```

The fog color uniform.

### nearUniform

```swift title="Declaration"
public let nearUniform: UniformNode
```

The near distance uniform.

### farUniform

```swift title="Declaration"
public let farUniform: UniformNode
```

The far distance uniform.

### densityUniform

```swift title="Declaration"
public let densityUniform: UniformNode
```

The density uniform.

### color

```swift title="Declaration"
public private(set) var color: Color
```

The current fog color.

### near

```swift title="Declaration"
public private(set) var near: CGFloat
```

The current near distance.

### far

```swift title="Declaration"
public private(set) var far: CGFloat
```

The current far distance.

### density

```swift title="Declaration"
public private(set) var density: CGFloat
```

The current density.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
```

### setValues

```swift title="Declaration"
public func setValues(color: Color, near: CGFloat, far: CGFloat, density: CGFloat)
```

Updates the fog values and invalidates the cache key when a value changes.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### apply

```swift title="Declaration"
public func apply(to baseSnippet: String, builder: NodeBuilder) -> String
```

Applies this fog node to a fragment color snippet.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

