---
title: "TSWShaderSource"
sidebar_label: "TSWShaderSource"
description: "Public class TSWShaderSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShaderSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(vertexShader: String, fragmentShader: String, defines: [String: String])
```

## Properties

### vertexShader

```swift title="Declaration"
@objc public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
@objc public var fragmentShader: String
```

### defines

```swift title="Declaration"
@objc public var defines: [String: String]
```

## Methods

### copy

```swift title="Declaration"
public func copy(_ other: TSWShaderSource) -> TSWShaderSource
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWShaderSource
```

### equals

```swift title="Declaration"
public func equals(_ other: TSWShaderSource) -> Bool
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialFacades.swift` and module `ThreeObjC`.

