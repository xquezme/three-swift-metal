---
title: "GLSLVersion"
sidebar_label: "GLSLVersion"
description: "The GLSL version of a shader material."
---

```swift title="Declaration"
public enum GLSLVersion: String, Sendable, Hashable, ExpressibleByStringLiteral
```

The GLSL version of a shader material.

```js
material.glslVersion = THREE.GLSL3;
```

```swift
material.glslVersion = GLSL3
```

## Enumeration Cases

### glsl1

```swift title="Declaration"
case glsl1 = "100"
case glsl3 = "300 es"
```

## Initializers

### init

```swift title="Declaration"
public init(stringLiteral value: String)
```

Creates a value from a string literal.

Defined in `Sources/ThreeMaterials/Core/GLSLVersion.swift` and module `ThreeMaterials`.

