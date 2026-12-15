---
title: "ASTLinker"
sidebar_label: "ASTLinker"
description: "Linker state attached to an AST node during transpilation."
---

```swift title="Declaration"
public final class ASTLinker
```

Linker state attached to an AST node during transpilation.

## Initializers

### init

```swift title="Declaration"
public init(reference: ASTNode? = nil, accesses: [ASTNode] = [], assignments: [ASTNode] = [])
```

## Properties

### reference

```swift title="Declaration"
public var reference: ASTNode?
```

### accesses

```swift title="Declaration"
public var accesses: [ASTNode]
```

### assignments

```swift title="Declaration"
public var assignments: [ASTNode]
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

