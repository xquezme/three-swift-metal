---
title: "ColladaAnimationChannel"
sidebar_label: "ColladaAnimationChannel"
description: "A parsed animation channel target."
---

```swift title="Declaration"
public struct ColladaAnimationChannel: Sendable, Equatable
```

A parsed animation channel target.

## Properties

### id

```swift title="Declaration"
public var id: String = ""
/// The target transform identifier.
```

The target node identifier.

### sid

```swift title="Declaration"
public var sid: String = ""
/// The selected member name.
```

### member

```swift title="Declaration"
public var member: String?
```

### indices

```swift title="Declaration"
public var indices: [Int]?
```

The selected array indices.

### arraySyntax

```swift title="Declaration"
public var arraySyntax: Bool = false
```

Whether the target uses array syntax.

### memberSyntax

```swift title="Declaration"
public var memberSyntax: Bool = false
```

Whether the target uses member syntax.

### sampler

```swift title="Declaration"
public var sampler: String = ""
}
```

The sampler identifier.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

