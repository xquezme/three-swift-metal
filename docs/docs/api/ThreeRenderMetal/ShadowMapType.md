---
title: "ShadowMapType"
sidebar_label: "ShadowMapType"
description: "The filtering algorithm used when sampling shadow maps."
---

```swift title="Declaration"
public enum ShadowMapType: Int, Sendable, CaseIterable
```

The filtering algorithm used when sampling shadow maps.

## Enumeration Cases

### basic

```swift title="Declaration"
case basic = 0
```

A single depth comparison per fragment.

### pcf

```swift title="Declaration"
case pcf = 1
```

A 3x3 percentage-closer filter kernel per fragment.

### pcfSoft

```swift title="Declaration"
case pcfSoft = 2
```

A 3x3 percentage-closer filter kernel with a smoother center-weighted response.

Defined in `Sources/ThreeRenderMetal/Scene/ShadowMapConfig.swift` and module `ThreeRenderMetal`.

