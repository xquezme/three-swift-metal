---
title: "TranspilerStatementInfo"
sidebar_label: "TranspilerStatementInfo"
description: "Flag-based statement descriptor used by transpiler utility helpers."
---

```swift title="Declaration"
public struct TranspilerStatementInfo: Sendable, Equatable
```

Flag-based statement descriptor used by transpiler utility helpers.

## Properties

### isFunctionDeclaration

```swift title="Declaration"
public var isFunctionDeclaration: Bool
```

### isFor

```swift title="Declaration"
public var isFor: Bool
```

### isWhile

```swift title="Declaration"
public var isWhile: Bool
```

### isConditional

```swift title="Declaration"
public var isConditional: Bool
```

### isSwitch

```swift title="Declaration"
public var isSwitch: Bool
```

### isStructDefinition

```swift title="Declaration"
public var isStructDefinition: Bool
```

Defined in `Sources/ThreeShaderTranspiler/Backend/TranspilerUtils.swift` and module `ThreeShaderTranspiler`.

