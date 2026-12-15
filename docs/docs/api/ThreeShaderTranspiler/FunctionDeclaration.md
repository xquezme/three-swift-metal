---
title: "FunctionDeclaration"
sidebar_label: "FunctionDeclaration"
description: "Public class FunctionDeclaration in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class FunctionDeclaration: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ type: String, _ name: String, _ params: [ASTNode] = [], _ body: [ASTNode] = [])
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### params

```swift title="Declaration"
public var params: [ASTNode]
```

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### isFunctionDeclaration

```swift title="Declaration"
public override var isFunctionDeclaration: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

