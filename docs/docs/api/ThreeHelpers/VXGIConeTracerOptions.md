---
title: "VXGIConeTracerOptions"
sidebar_label: "VXGIConeTracerOptions"
description: "Options for createConeTracer."
---

```swift title="Declaration"
public struct VXGIConeTracerOptions: Sendable
```

Options for `createConeTracer`.

## Properties

### radianceNode

```swift title="Declaration"
public var radianceNode: VXGITexture3D?
```

The radiance texture to gather from. If `nil`, only occlusion is computed.

### directionalNode

```swift title="Declaration"
public var directionalNode: VXGITexture3D?
```

The directional radiance texture of the coarser levels.

### maxSteps

```swift title="Declaration"
public var maxSteps: Int
```

Upper bound of steps per cone.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

