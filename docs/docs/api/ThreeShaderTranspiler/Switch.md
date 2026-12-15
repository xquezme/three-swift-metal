---
title: "Switch"
sidebar_label: "Switch"
description: "Public class Switch in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class Switch: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ discriminant: ASTNode, _ cases: [ASTNode])
```

## Properties

### discriminant

```swift title="Declaration"
public var discriminant: ASTNode
```

### cases

```swift title="Declaration"
public var cases: [ASTNode]
```

### isSwitch

```swift title="Declaration"
public override var isSwitch: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

