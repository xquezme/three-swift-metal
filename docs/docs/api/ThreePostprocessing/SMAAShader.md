---
title: "SMAAShader"
sidebar_label: "SMAAShader"
description: "SMAA edge, weights, and blend shader definitions."
---

```swift title="Declaration"
public enum SMAAShader
```

SMAA edge, weights, and blend shader definitions.

```js
const pass = new SMAAPass();
```

```swift
let shaders = SMAAShader.edges
```

## Properties

### edges

```swift title="Declaration"
public static var edges: ShaderPass.Shader
```

### edgesVertex

```swift title="Declaration"
public static let edgesVertex = #"""
```

### edgesFragment

```swift title="Declaration"
public static let edgesFragment = #"""
```

### edgesDefines

```swift title="Declaration"
public static let edgesDefines: [String: String] = [:]
```

### weights

```swift title="Declaration"
public static var weights: ShaderPass.Shader
```

### weightsVertex

```swift title="Declaration"
public static let weightsVertex = #"""
```

### weightsFragment

```swift title="Declaration"
public static let weightsFragment = #"""
```

### weightsDefines

```swift title="Declaration"
public static let weightsDefines: [String: String] = [:]
```

### blend

```swift title="Declaration"
public static var blend: ShaderPass.Shader
```

### blendVertex

```swift title="Declaration"
public static let blendVertex = #"""
```

### blendFragment

```swift title="Declaration"
public static let blendFragment = #"""
```

### blendDefines

```swift title="Declaration"
public static let blendDefines: [String: String] = [:]
```

### edgesUniforms

```swift title="Declaration"
public static var edgesUniforms: [String: Uniform]
```

### weightsUniforms

```swift title="Declaration"
public static var weightsUniforms: [String: Uniform]
```

### blendUniforms

```swift title="Declaration"
public static var blendUniforms: [String: Uniform]
```

Defined in `Sources/ThreePostprocessing/Shaders/SMAAShader.swift` and module `ThreePostprocessing`.

