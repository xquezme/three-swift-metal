---
title: "SwitchCase"
sidebar_label: "SwitchCase"
description: "Public class SwitchCase in ThreeShaderTranspiler."
---

```swift title="Declaration"
public final class SwitchCase: ASTNode
```

## Initializers

### init

```swift title="Declaration"
public init(_ body: [ASTNode], _ conditions: [ASTNode]? = nil)
```

## Properties

### body

```swift title="Declaration"
public var body: [ASTNode]
```

### conditions

```swift title="Declaration"
public var conditions: [ASTNode]?
```

### isDefault

```swift title="Declaration"
public let isDefault: Bool
```

### isSwitchCase

```swift title="Declaration"
public override var isSwitchCase: Bool
```

Defined in `Sources/ThreeShaderTranspiler/AST/ASTNodes.swift` and module `ThreeShaderTranspiler`.

