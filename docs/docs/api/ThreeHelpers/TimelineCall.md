---
title: "TimelineCall"
sidebar_label: "TimelineCall"
description: "One recorded call in a timeline frame."
---

```swift title="Declaration"
public struct TimelineCall: Sendable, Codable, Equatable
```

One recorded call in a timeline frame.

## Properties

### method

```swift title="Declaration"
public var method: String
```

The call method name.

### name

```swift title="Declaration"
public var name: String
```

The display name or summary.

### start

```swift title="Declaration"
public var start: Double
```

The start time in milliseconds relative to the frame start.

### duration

```swift title="Declaration"
public var duration: Double
```

The duration in milliseconds.

### gpu

```swift title="Declaration"
public var gpu: Double
```

The GPU time in milliseconds.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

