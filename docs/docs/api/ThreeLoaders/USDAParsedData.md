---
title: "USDAParsedData"
sidebar_label: "USDAParsedData"
description: "Parsed USDA spec data keyed by prim path."
---

```swift title="Declaration"
public struct USDAParsedData: Sendable, Equatable
```

Parsed USDA spec data keyed by prim path.

## Properties

### specsByPath

```swift title="Declaration"
public var specsByPath: [String: USDASpec]
```

Specs keyed by absolute prim or property path.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

