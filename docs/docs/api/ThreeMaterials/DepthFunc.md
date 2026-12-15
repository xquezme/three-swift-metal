---
title: "DepthFunc"
sidebar_label: "DepthFunc"
description: "The depth comparison function used by a material."
---

```swift title="Declaration"
public enum DepthFunc: Int, Sendable, Hashable
```

The depth comparison function used by a material.

```js
material.depthFunc = THREE.AlwaysDepth;
```

```swift
material.depthFunc = AlwaysDepth
```

## Enumeration Cases

### never

```swift title="Declaration"
case never = 0
```

### always

```swift title="Declaration"
case always = 1
```

### less

```swift title="Declaration"
case less = 2
```

### lessEqual

```swift title="Declaration"
case lessEqual = 3
```

### equal

```swift title="Declaration"
case equal = 4
```

### greaterEqual

```swift title="Declaration"
case greaterEqual = 5
```

### greater

```swift title="Declaration"
case greater = 6
```

### notEqual

```swift title="Declaration"
case notEqual = 7
```

Defined in `Sources/ThreeMaterials/Basic/DepthFunc.swift` and module `ThreeMaterials`.

