---
title: "USDAFieldValue"
sidebar_label: "USDAFieldValue"
description: "A parsed USDA attribute value."
---

```swift title="Declaration"
public indirect enum USDAFieldValue: Sendable, Equatable
```

A parsed USDA attribute value.

## Enumeration Cases

### undefined

```swift title="Declaration"
case undefined
```

An undefined value.

### null

```swift title="Declaration"
case null
```

A null value.

### string

```swift title="Declaration"
case string(String)
```

A string value.

### number

```swift title="Declaration"
case number(Double)
```

A numeric value.

### bool

```swift title="Declaration"
case bool(Bool)
```

A Boolean value.

### array

```swift title="Declaration"
case array([USDAFieldValue])
```

An array value.

### object

```swift title="Declaration"
case object([String: USDAFieldValue])
```

An object value.

## Properties

### stringValue

```swift title="Declaration"
public var stringValue: String?
```

Returns the string value when the value is a string.

### numberValue

```swift title="Declaration"
public var numberValue: Double?
```

Returns the numeric value when the value is a number.

### arrayValue

```swift title="Declaration"
public var arrayValue: [USDAFieldValue]?
```

Returns the array elements when the value is an array.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

