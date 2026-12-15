---
title: "VXGISample"
sidebar_label: "VXGISample"
description: "One evaluated GI and AO sample."
---

```swift title="Declaration"
public struct VXGISample: Sendable
```

One evaluated GI and AO sample.

## Properties

### color

```swift title="Declaration"
public var color: Vector3
```

### ao

```swift title="Declaration"
public var ao: CGFloat
```

The ambient occlusion visibility.

### gi

```swift title="Declaration"
public var gi: Vector3
```

The indirect diffuse irradiance.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

