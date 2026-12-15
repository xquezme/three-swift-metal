---
title: "Program"
sidebar_label: "Program"
description: "Public class Program in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Program: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ body: [ASTNode] = [], structTypes: [String: ASTNode] = [:])
```

## Properties

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### structTypes

```swift title="Declaration"
public var structTypes: [String: ASTNode]
```

### isProgram

```swift title="Declaration"
public override var isProgram: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

