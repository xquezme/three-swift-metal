---
title: "USDAParser"
sidebar_label: "USDAParser"
description: "Parses ASCII USDA text into text trees and spec data."
---

```swift title="Declaration"
public struct USDAParser: Sendable
```

Parses ASCII USDA text into text trees and spec data.

```js
const parser = new USDAParser();
const data = parser.parseData( text );
```

```swift
let parser = USDAParser()
let data = parser.parseData(text)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a parser.

## Methods

### parseText

```swift title="Declaration"
public func parseText(_ text: String) -> USDAObject
```

Parses USDA text into a nested text tree.

The parser strips comments, joins multiline arrays, and keeps value
metadata blocks separate from the field values.

```js
const root = parser.parseText( text );
```

```swift
let root = parser.parseText(text)
```

### parseData

```swift title="Declaration"
public func parseData(_ text: String) -> USDAParsedData
```

Parses USDA text and returns spec data keyed by prim path.

```js
const data = parser.parseData( text );
```

```swift
let data = parser.parseData(text)
```

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

