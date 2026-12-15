---
title: "CityGeneratorUtils"
sidebar_label: "CityGeneratorUtils"
description: "Shared helpers for procedural city generators."
---

```swift title="Declaration"
public enum CityGeneratorUtils: Sendable
```

Shared helpers for procedural city generators.

## Methods

### part

```swift title="Declaration"
public static func part(_ geometry: BufferGeometry, _ id: Int) -> BufferGeometry
```

Ensures a geometry is indexed and tags each vertex with a part identifier.

Defined in `Sources/ThreeHelpers/Generators/CityGenerators.swift` and module `ThreeHelpers`.

