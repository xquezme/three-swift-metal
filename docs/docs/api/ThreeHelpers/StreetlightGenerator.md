---
title: "StreetlightGenerator"
sidebar_label: "StreetlightGenerator"
description: "Generates instanced streetlights from merged base, pole, arm, head, and lens parts."
---

```swift title="Declaration"
public final class StreetlightGenerator: InstancedMeshGenerator
```

Generates instanced streetlights from merged base, pole, arm, head, and lens parts.

## Initializers

### init

```swift title="Declaration"
public init(parameters: [String: Any] = [:])
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults: [String: CGFloat] = ["height": 9, "reach": 2.4, "radius": 0.1]
```

Default streetlight dimensions.

Defined in `Sources/ThreeHelpers/Generators/CityGenerators.swift` and module `ThreeHelpers`.

