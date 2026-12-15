---
title: "BenchGenerator"
sidebar_label: "BenchGenerator"
description: "Generates instanced city benches from merged box parts."
---

```swift title="Declaration"
public final class BenchGenerator: InstancedMeshGenerator
```

Generates instanced city benches from merged box parts.

```js
const benches = new BenchGenerator( { length: 1.8 } );
const mesh = benches.build( placements );
```

```swift
let benches = BenchGenerator(parameters: ["length": CGFloat(1.8)])
let mesh = benches.build(placements)
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: [String: Any] = [:])
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults: [String: CGFloat] = [
    "length": 1.8, "depth": 0.55, "seatHeight": 0.45, "backHeight": 0.85,
]
```

Default bench dimensions.

Defined in `Sources/ThreeHelpers/Generators/CityGenerators.swift` and module `ThreeHelpers`.

