---
title: "USDCParser"
sidebar_label: "USDCParser"
description: "Parses binary USDC crate data into spec data keyed by prim path."
---

```swift title="Declaration"
public struct USDCParser: Sendable
```

Parses binary USDC crate data into spec data keyed by prim path.

```js
const parser = new USDCParser();
const data = parser.parseData( buffer );
```

```swift
let parser = USDCParser()
let data = parser.parseData(buffer)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a parser.

## Methods

### parseData

```swift title="Declaration"
public func parseData(_ buffer: Data) -> USDAParsedData
```

Parses binary USDC crate data and returns spec data keyed by prim path.

```js
const data = parser.parseData( buffer );
```

```swift
let data = parser.parseData(buffer)
```

Defined in `Sources/ThreeLoaders/Models/USDCParser.swift` and module `ThreeLoaders`.

