---
title: "FunctionCall"
sidebar_label: "FunctionCall"
description: "Public class FunctionCall in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class FunctionCall: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ name: String, _ params: [ASTNode] = [])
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

### isFunctionCall

```swift title="Declaration"
public override var isFunctionCall: Bool
```

## Methods

### getType

```swift title="Declaration"
public override func getType() -> String?
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

