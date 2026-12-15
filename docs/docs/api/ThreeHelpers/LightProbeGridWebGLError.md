---
title: "LightProbeGridWebGLError"
sidebar_label: "LightProbeGridWebGLError"
description: "Errors thrown by LightProbeGridWebGL baking."
---

```swift title="Declaration"
public enum LightProbeGridWebGLError: Error, Sendable
```

Errors thrown by `LightProbeGridWebGL` baking.

## Enumeration Cases

### invalidProbeRange

```swift title="Declaration"
case invalidProbeRange
```

Probe start, count, or range is outside the grid.

### invalidPassCount

```swift title="Declaration"
case invalidPassCount
```

Pass or bounce counts are not non-negative integers.

### rangedBounce

```swift title="Declaration"
case rangedBounce
```

A ranged bake uses bounces instead of the pass parameter.

### indirectPassStart

```swift title="Declaration"
case indirectPassStart
```

An indirect pass did not begin at probe zero.

### renderFailed

```swift title="Declaration"
case renderFailed
```

Cubemap render failed.

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridWebGL.swift` and module `ThreeHelpers`.

