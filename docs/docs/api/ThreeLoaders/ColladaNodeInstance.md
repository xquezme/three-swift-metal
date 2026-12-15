---
title: "ColladaNodeInstance"
sidebar_label: "ColladaNodeInstance"
description: "A parsed node instance."
---

```swift title="Declaration"
public struct ColladaNodeInstance: Sendable, Equatable
```

A parsed node instance.

## Properties

### id

```swift title="Declaration"
public var id: String = ""
/// Material targets keyed by symbol.
```

The referenced resource identifier.

### materials

```swift title="Declaration"
public var materials: [String: String] = [:]
```

### skeletons

```swift title="Declaration"
public var skeletons: [String] = []
```

Skeleton root identifiers.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

