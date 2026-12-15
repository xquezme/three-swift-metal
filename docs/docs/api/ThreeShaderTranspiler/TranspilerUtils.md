---
title: "TranspilerUtils"
sidebar_label: "TranspilerUtils"
description: "Pure utility helpers used by the transpiler."
---

```swift title="Declaration"
public enum TranspilerUtils: Sendable
```

Pure utility helpers used by the transpiler.

```js
toFloatType( 'ivec3' );
```

```swift
TranspilerUtils.toFloatType("ivec3")
```

## Methods

### isExpression

```swift title="Declaration"
public static func isExpression(_ statement: TranspilerStatementInfo) -> Bool
```

Returns whether a statement descriptor is an expression statement.

### isPrimitive

```swift title="Declaration"
public static func isPrimitive(_ value: String) -> Bool
```

Returns whether a literal string represents a GLSL primitive value.

### isBuiltinType

```swift title="Declaration"
public static func isBuiltinType(_ value: String) -> Bool
```

Returns whether a type name is a GLSL builtin type.

### toFloatType

```swift title="Declaration"
public static func toFloatType(_ type: String) -> String
```

Converts integer and signed/unsigned vector types to their float equivalents.

Defined in `Sources/ThreeShaderTranspiler/Backend/TranspilerUtils.swift` and module `ThreeShaderTranspiler`.

