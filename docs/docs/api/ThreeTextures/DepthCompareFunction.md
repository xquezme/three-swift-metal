---
title: "DepthCompareFunction"
sidebar_label: "DepthCompareFunction"
description: "The depth comparison function used for depth textures."
---

```swift title="Declaration"
public enum DepthCompareFunction: Int, Sendable, Hashable
```

The depth comparison function used for depth textures.

```js
depthTexture.compareFunction = THREE.LessEqualCompare;
```

```swift
depthTexture.compareFunction = LessEqualCompare
```

## Enumeration Cases

### never

```swift title="Declaration"
case never = 512
```

### less

```swift title="Declaration"
case less = 513
```

### equal

```swift title="Declaration"
case equal = 514
```

### lessEqual

```swift title="Declaration"
case lessEqual = 515
```

### greater

```swift title="Declaration"
case greater = 516
```

### notEqual

```swift title="Declaration"
case notEqual = 517
```

### greaterEqual

```swift title="Declaration"
case greaterEqual = 518
```

### always

```swift title="Declaration"
case always = 519
```

Defined in `Sources/ThreeTextures/Utilities/DepthCompareFunction.swift` and module `ThreeTextures`.

