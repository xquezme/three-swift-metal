---
title: "ColladaAnimation"
sidebar_label: "ColladaAnimation"
description: "A parsed animation."
---

```swift title="Declaration"
public struct ColladaAnimation: Sendable, Equatable
```

A parsed animation.

## Properties

### sources

```swift title="Declaration"
public var sources: [String: ColladaParserSource] = [:]
```

Sources keyed by identifier.

### samplers

```swift title="Declaration"
public var samplers: [String: ColladaAnimationSampler] = [:]
```

Samplers keyed by identifier.

### channels

```swift title="Declaration"
public var channels: [String: ColladaAnimationChannel] = [:]
```

Channels keyed by target.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

