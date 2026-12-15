---
title: "FunctionParameter"
sidebar_label: "FunctionParameter"
description: "Public class FunctionParameter in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class FunctionParameter: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ type: String, _ name: String, _ qualifier: String? = nil, _ immutable: Bool = true)
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### qualifier

```swift title="Declaration"
public var qualifier: String?
```

### immutable

```swift title="Declaration"
public var immutable: Bool
```

### isFunctionParameter

```swift title="Declaration"
public override var isFunctionParameter: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

