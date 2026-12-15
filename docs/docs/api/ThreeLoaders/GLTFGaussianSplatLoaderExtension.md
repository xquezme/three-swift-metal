---
title: "GLTFGaussianSplatLoaderExtension"
sidebar_label: "GLTFGaussianSplatLoaderExtension"
description: "A glTF loader plugin for KHR_gaussian_splatting primitives."
---

```swift title="Declaration"
public final class GLTFGaussianSplatLoaderExtension: GLTFLoaderExtension
```

A glTF loader plugin for `KHR_gaussian_splatting` primitives.

```js
const loader = new GLTFLoader();
loader.register( ( parser ) => new GLTFGaussianSplatLoaderExtension( parser ) );
```

```swift
let loader = GLTFLoader()
loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
```

## Initializers

### init

```swift title="Declaration"
public init(parser: GLTFParser)
```

Creates the extension for a parser.

## Properties

### name

```swift title="Declaration"
public let name = "KHR_gaussian_splatting"
/// The glTF parser.
```

The extension name.

### parser

```swift title="Declaration"
public let parser: GLTFParser
```

## Methods

### loadMesh

```swift title="Declaration"
public func loadMesh(_ meshIndex: Int) throws -> Object3D?
```

Loads a mesh when its primitives use `KHR_gaussian_splatting`.

Defined in `Sources/ThreeLoaders/Core/GLTFGaussianSplatLoaderExtension.swift` and module `ThreeLoaders`.

