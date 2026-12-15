---
title: "TSL"
sidebar_label: "TSL"
description: "Named TSL constants."
---

```swift title="Declaration"
public enum TSL
```

Named TSL constants.

## Properties

### PI

```swift title="Declaration"
public static let PI = ConstNode(Float.pi, nodeType: "float")
```

The float constant pi.

### TWO_PI

```swift title="Declaration"
public static let TWO_PI = ConstNode(Float.pi * 2, nodeType: "float")
```

The float constant two pi.

### HALF_PI

```swift title="Declaration"
public static let HALF_PI = ConstNode(Float.pi * 0.5, nodeType: "float")
```

The float constant half pi.

### EPSILON

```swift title="Declaration"
public static let EPSILON = ConstNode(Float(1e-6), nodeType: "float")
```

The float epsilon constant.

### INFINITY

```swift title="Declaration"
public static let INFINITY = ConstNode(Float(1e6), nodeType: "float")
```

The float infinity constant.

Defined in `Sources/ThreeNodes/TSL.swift` and module `ThreeNodes`.

