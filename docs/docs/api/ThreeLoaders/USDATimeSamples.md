---
title: "USDATimeSamples"
sidebar_label: "USDATimeSamples"
description: "Time samples for an attribute spec."
---

```swift title="Declaration"
public struct USDATimeSamples: Sendable, Equatable
```

Time samples for an attribute spec.

## Properties

### times

```swift title="Declaration"
public var times: [Double]
```

Sample times in ascending order.

### values

```swift title="Declaration"
public var values: [USDAFieldValue]
```

Sample values in the same order as the times.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

