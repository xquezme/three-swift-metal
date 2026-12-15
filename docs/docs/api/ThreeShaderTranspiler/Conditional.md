---
title: "Conditional"
sidebar_label: "Conditional"
description: "Public class Conditional in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Conditional: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ cond: ASTNode? = nil, _ body: [ASTNode] = [])
```

## Properties

### cond

```swift title="Declaration"
public var cond: ASTNode?
```

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### elseConditional

```swift title="Declaration"
public var elseConditional: ASTNode?
```

### isConditional

```swift title="Declaration"
public override var isConditional: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

