---
title: "While"
sidebar_label: "While"
description: "Public class While in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class While: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ condition: ASTNode?, _ body: [ASTNode] = [], _ doWhile: Bool = false)
```

## Properties

### condition

```swift title="Declaration"
public var condition: ASTNode?
```

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### doWhile

```swift title="Declaration"
public var doWhile: Bool
```

### isWhile

```swift title="Declaration"
public override var isWhile: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

