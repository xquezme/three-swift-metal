---
title: "VariableDeclaration"
sidebar_label: "VariableDeclaration"
description: "Public class VariableDeclaration in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class VariableDeclaration: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ type: String,
    _ name: String,
    _ value: ASTNode? = nil,
    _ next: ASTNode? = nil,
    _ immutable: Bool = false,
)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### value

```swift title="Declaration"
public var value: ASTNode?
```

### next

```swift title="Declaration"
public var next: ASTNode?
```

### immutable

```swift title="Declaration"
public var immutable: Bool
```

### isVariableDeclaration

```swift title="Declaration"
public override var isVariableDeclaration: Bool
```

### isAssignment

```swift title="Declaration"
public override var isAssignment: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

