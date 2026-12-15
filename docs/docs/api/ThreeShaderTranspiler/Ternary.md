---
title: "Ternary"
sidebar_label: "Ternary"
description: "Public class Ternary in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Ternary: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ cond: ASTNode, _ left: ASTNode, _ right: ASTNode)
```

## Properties

### cond

```swift title="Declaration"
public var cond: ASTNode
```

### left

```swift title="Declaration"
public var left: ASTNode
```

### right

```swift title="Declaration"
public var right: ASTNode
```

### isTernary

```swift title="Declaration"
public override var isTernary: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

