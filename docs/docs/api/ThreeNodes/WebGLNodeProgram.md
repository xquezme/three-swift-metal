---
title: "WebGLNodeProgram"
sidebar_label: "WebGLNodeProgram"
description: "A native node program wrapper identified by a unique ID and cache key."
---

```swift title="Declaration"
public final class WebGLNodeProgram: Hashable
```

A native node program wrapper identified by a unique ID and cache key.

## Initializers

### init

```swift title="Declaration"
public init(cacheKey: String, program: NodeShaderProgram)
```

Creates a native node program wrapper.

## Properties

### id

```swift title="Declaration"
nonisolated public let id: Int
```

The program identifier.

### cacheKey

```swift title="Declaration"
public let cacheKey: String
```

The program cache key.

### program

```swift title="Declaration"
public let program: NodeShaderProgram
```

The generated Metal program.

### source

```swift title="Declaration"
public var source: String
```

The generated Metal source.

### vertexFunction

```swift title="Declaration"
public var vertexFunction: String
```

The vertex function name.

### fragmentFunction

```swift title="Declaration"
public var fragmentFunction: String
```

The fragment function name.

### uniformNames

```swift title="Declaration"
public var uniformNames: [String]
```

The uniform field names in declaration order.

### uniformBindings

```swift title="Declaration"
public var uniformBindings: [NodeUniformBinding]
```

The uniform bindings.

### textureBindings

```swift title="Declaration"
public var textureBindings: [NodeTextureBinding]
```

The texture bindings.

## Methods

### operator ==

```swift title="Declaration"
nonisolated public static func == (lhs: WebGLNodeProgram, rhs: WebGLNodeProgram) -> Bool
```

### hash

```swift title="Declaration"
nonisolated public func hash(into hasher: inout Hasher)
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

