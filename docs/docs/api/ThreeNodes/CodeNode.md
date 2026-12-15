---
title: "CodeNode"
sidebar_label: "CodeNode"
description: "A node holding native code registered with the shader."
---

```swift title="Declaration"
open class CodeNode: Node
```

A node holding native code registered with the shader.

## Initializers

### init

```swift title="Declaration"
public init(_ code: String = "", includes: [Node] = [], language: String = "")
```

Creates a code node.

## Properties

### code

```swift title="Declaration"
public var code: String
```

The native code snippet.

### includes

```swift title="Declaration"
public var includes: [Node]
```

Included code nodes.

### language

```swift title="Declaration"
public var language: String
```

The native language name.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

