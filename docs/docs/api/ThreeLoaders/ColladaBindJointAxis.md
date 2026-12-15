---
title: "ColladaBindJointAxis"
sidebar_label: "ColladaBindJointAxis"
description: "A parsed bound joint axis."
---

```swift title="Declaration"
public struct ColladaBindJointAxis: Sendable, Equatable
```

A parsed bound joint axis.

## Properties

### target

```swift title="Declaration"
public var target: String = ""
/// The joint axis reference.
```

The target node identifier.

### axis

```swift title="Declaration"
public var axis: String?
```

### jointIndex

```swift title="Declaration"
public var jointIndex: String?
```

The joint index.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

