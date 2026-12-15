---
title: "ShaderValueType"
sidebar_label: "ShaderValueType"
description: "The GLSL value types supported in shader interface declarations."
---

```swift title="Declaration"
public enum ShaderValueType: String, Equatable, Sendable
```

The GLSL value types supported in shader interface declarations.

## Enumeration Cases

### float

```swift title="Declaration"
case float
```

A single-precision floating-point scalar.

### int

```swift title="Declaration"
case int
```

A signed integer scalar.

### uint

```swift title="Declaration"
case uint
```

An unsigned integer scalar.

### bool

```swift title="Declaration"
case bool
```

A boolean scalar.

### vec2

```swift title="Declaration"
case vec2
```

A two-component floating-point vector.

### vec3

```swift title="Declaration"
case vec3
```

A three-component floating-point vector.

### vec4

```swift title="Declaration"
case vec4
```

A four-component floating-point vector.

### ivec2

```swift title="Declaration"
case ivec2
```

A two-component signed integer vector.

### ivec3

```swift title="Declaration"
case ivec3
```

A three-component signed integer vector.

### ivec4

```swift title="Declaration"
case ivec4
```

A four-component signed integer vector.

### uvec2

```swift title="Declaration"
case uvec2
```

A two-component unsigned integer vector.

### uvec3

```swift title="Declaration"
case uvec3
```

A three-component unsigned integer vector.

### uvec4

```swift title="Declaration"
case uvec4
```

A four-component unsigned integer vector.

### bvec2

```swift title="Declaration"
case bvec2
```

A two-component boolean vector.

### bvec3

```swift title="Declaration"
case bvec3
```

A three-component boolean vector.

### bvec4

```swift title="Declaration"
case bvec4
```

A four-component boolean vector.

### mat2

```swift title="Declaration"
case mat2
```

A two-by-two floating-point matrix.

### mat2x3

```swift title="Declaration"
case mat2x3
```

A two-column, three-row floating-point matrix.

### mat2x4

```swift title="Declaration"
case mat2x4
```

A two-column, four-row floating-point matrix.

### mat3x2

```swift title="Declaration"
case mat3x2
```

A three-column, two-row floating-point matrix.

### mat3

```swift title="Declaration"
case mat3
```

A three-by-three floating-point matrix.

### mat3x4

```swift title="Declaration"
case mat3x4
```

A three-column, four-row floating-point matrix.

### mat4x2

```swift title="Declaration"
case mat4x2
```

A four-column, two-row floating-point matrix.

### mat4x3

```swift title="Declaration"
case mat4x3
```

A four-column, three-row floating-point matrix.

### mat4

```swift title="Declaration"
case mat4
```

A four-by-four floating-point matrix.

### sampler2D

```swift title="Declaration"
case sampler2D
```

A two-dimensional texture sampler.

### samplerCube

```swift title="Declaration"
case samplerCube
```

A cube-map texture sampler.

### sampler3D

```swift title="Declaration"
case sampler3D
```

A three-dimensional texture sampler.

### sampler2DArray

```swift title="Declaration"
case sampler2DArray
```

A two-dimensional array texture sampler.

## Properties

### isSampler

```swift title="Declaration"
public var isSampler: Bool
```

Whether this type is a texture sampler excluded from uniform buffers.

Defined in `Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

