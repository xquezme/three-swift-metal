---
title: "ColladaVisualScene"
sidebar_label: "ColladaVisualScene"
description: "A parsed visual scene."
---

```swift title="Declaration"
public struct ColladaVisualScene: Sendable, Equatable
```

A parsed visual scene.

## Properties

### name

```swift title="Declaration"
public var name: String?
```

The visual scene name.

### children

```swift title="Declaration"
public var children: [ColladaParserNode] = []
```

Top-level scene nodes.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

