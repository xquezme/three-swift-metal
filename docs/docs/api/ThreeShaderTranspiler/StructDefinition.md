---
title: "StructDefinition"
sidebar_label: "StructDefinition"
description: "Public class StructDefinition in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class StructDefinition: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ name: String, _ members: [StructMember] = [])
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

### members

```swift title="Declaration"
public var members: [StructMember]
```

### isStructDefinition

```swift title="Declaration"
public override var isStructDefinition: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

