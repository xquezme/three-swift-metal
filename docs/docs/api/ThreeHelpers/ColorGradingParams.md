---
title: "ColorGradingParams"
sidebar_label: "ColorGradingParams"
description: "The full color grading parameter set used by the LUT math functions."
---

```swift title="Declaration"
public struct ColorGradingParams: Sendable, Equatable, Codable
```

The full color grading parameter set used by the LUT math functions.

## Properties

### exposure

```swift title="Declaration"
public var exposure: Double = 0
```

The exposure in stops.

### brightness

```swift title="Declaration"
public var brightness: Double = 0
```

The brightness offset.

### contrast

```swift title="Declaration"
public var contrast: Double = 1.0
```

The contrast scale.

### contrastPivot

```swift title="Declaration"
public var contrastPivot: Double = 0.5
```

The contrast pivot.

### gamma

```swift title="Declaration"
public var gamma: Double = 1.0
```

The display gamma.

### saturation

```swift title="Declaration"
public var saturation: Double = 1.0
```

The saturation scale.

### vibrance

```swift title="Declaration"
public var vibrance: Double = 0
```

The vibrance amount.

### temperature

```swift title="Declaration"
public var temperature: Double = 0
```

The white balance temperature.

### tint

```swift title="Declaration"
public var tint: Double = 0
```

The white balance tint.

### hueShift

```swift title="Declaration"
public var hueShift: Double = 0
```

The hue shift in degrees.

### lift

```swift title="Declaration"
public var lift: ColorWheelValues = ColorWheelValues()
```

The shadow lift wheel.

### gammaBal

```swift title="Declaration"
public var gammaBal: ColorWheelValues = ColorWheelValues()
```

The midtone gamma balance wheel.

### gain

```swift title="Declaration"
public var gain: ColorWheelValues = ColorWheelValues()
```

The highlight gain wheel.

### offset

```swift title="Declaration"
public var offset: ColorWheelValues = ColorWheelValues()
```

The offset wheel.

### channelMixer

```swift title="Declaration"
public var channelMixer: ChannelMixer = ChannelMixer.identity
```

The channel mixer matrix.

### curves

```swift title="Declaration"
public var curves: CurveSet = CurveSet.identity
```

The tone curves.

### importedCubes

```swift title="Declaration"
public var importedCubes: [String: ImportedCubeInfo]? = nil
```

The imported cubes keyed by pipeline step name.

### rendererToneMapping

```swift title="Declaration"
public var rendererToneMapping: Int? = nil
```

An optional renderer tone mapping raw value used by saved presets.

### rendererExposure

```swift title="Declaration"
public var rendererExposure: Double? = nil
```

An optional renderer exposure used by saved presets.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

