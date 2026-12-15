---
title: "ColladaEffectParameters"
sidebar_label: "ColladaEffectParameters"
description: "Parsed effect technique parameters."
---

```swift title="Declaration"
public struct ColladaEffectParameters: Sendable, Equatable
```

Parsed effect technique parameters.

## Properties

### emission

```swift title="Declaration"
public var emission: ColladaParserEffectParameter?
```

The emission parameter.

### diffuse

```swift title="Declaration"
public var diffuse: ColladaParserEffectParameter?
```

The diffuse parameter.

### specular

```swift title="Declaration"
public var specular: ColladaParserEffectParameter?
```

The specular parameter.

### bump

```swift title="Declaration"
public var bump: ColladaParserEffectParameter?
```

The bump parameter.

### ambient

```swift title="Declaration"
public var ambient: ColladaParserEffectParameter?
```

The ambient parameter.

### shininess

```swift title="Declaration"
public var shininess: ColladaParserEffectParameter?
```

The shininess parameter.

### transparency

```swift title="Declaration"
public var transparency: ColladaParserEffectParameter?
```

The transparency parameter.

### transparent

```swift title="Declaration"
public var transparent: ColladaEffectTransparent?
```

The transparent parameter and opaque mode.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

