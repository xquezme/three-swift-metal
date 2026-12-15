---
title: "ColladaParserEffectParameter"
sidebar_label: "ColladaParserEffectParameter"
description: "A parsed effect parameter value."
---

```swift title="Declaration"
public struct ColladaParserEffectParameter: Sendable, Equatable
```

A parsed effect parameter value.

## Properties

### color

```swift title="Declaration"
public var color: [CGFloat]?
```

The color elements.

### float

```swift title="Declaration"
public var float: CGFloat?
```

The scalar value.

### texture

```swift title="Declaration"
public var texture: ColladaEffectTexture?
```

The texture reference.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

