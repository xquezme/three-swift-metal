---
title: "MetalFrameMetricsRecorder"
sidebar_label: "MetalFrameMetricsRecorder"
description: "An actor that accumulates frame timestamps and publishes frame timing snapshots."
---

```swift title="Declaration"
public actor MetalFrameMetricsRecorder
```

An actor that accumulates frame timestamps and publishes frame timing snapshots.

The render host records timestamps from the main actor and awaits snapshots from anywhere
without sharing mutable timing state across isolation domains.

## Initializers

### init

```swift title="Declaration"
public init(capacity: Int = 240)
```

Creates a recorder retaining up to `capacity` recent frame timestamps.

## Methods

### record

```swift title="Declaration"
public func record(_ timestamp: TimeInterval)
```

Records a frame timestamp in seconds.

### snapshot

```swift title="Declaration"
public func snapshot() -> MetalFrameMetrics
```

Returns timing statistics for the retained frame timestamps.

### reset

```swift title="Declaration"
public func reset()
```

Discards all recorded timestamps.

Defined in `Sources/ThreeRenderMetal/Platform/MetalFrameMetrics.swift` and module `ThreeRenderMetal`.

