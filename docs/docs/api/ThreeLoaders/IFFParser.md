---
title: "IFFParser"
sidebar_label: "IFFParser"
description: "Parses LightWave IFF data into a LightWave Object tree."
---

```swift title="Declaration"
public final class IFFParser
```

Parses LightWave IFF data into a LightWave Object tree.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an IFF parser.

## Methods

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) -> [String: Any]
```

Parses an IFF buffer and returns the resulting LightWave tree.

Defined in `Sources/ThreeLoaders/Models/LWOParsers.swift` and module `ThreeLoaders`.

