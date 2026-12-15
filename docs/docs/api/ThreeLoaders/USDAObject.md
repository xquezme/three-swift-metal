---
title: "USDAObject"
sidebar_label: "USDAObject"
description: "A parsed USDA text node."
---

```swift title="Declaration"
public struct USDAObject: Sendable, Equatable
```

A parsed USDA text node.

Keys keep their insertion order. Metadata blocks from `name = value ( ... )`
entries are stored separately by field name.

## Nested Types

### Value

```swift title="Declaration"
public indirect enum Value: Sendable, Equatable
```

A text node value.

#### Enumeration Cases

##### string

```swift title="Declaration"
case string(String)
```

A scalar text value.

##### object

```swift title="Declaration"
case object(USDAObject)
```

A nested text node.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty text node.

## Properties

### keys

```swift title="Declaration"
public private(set) var keys: [String] = []
```

Field names in insertion order.

### valueMetadata

```swift title="Declaration"
public private(set) var valueMetadata: [String: USDAObject] = [:]
```

Value metadata keyed by field name.

## Methods

### string

```swift title="Declaration"
public func string(forKey key: String) -> String?
```

Returns the string value for a field name.

### object

```swift title="Declaration"
public func object(forKey key: String) -> USDAObject?
```

Returns the nested node for a field name.

### metadata

```swift title="Declaration"
public func metadata(forKey key: String) -> USDAObject?
```

Returns the metadata node for a field name.

### setString

```swift title="Declaration"
public mutating func setString(_ value: String, forKey key: String)
```

Sets a string value for a field name.

### setObject

```swift title="Declaration"
public mutating func setObject(_ value: USDAObject, forKey key: String)
```

Sets a nested node for a field name.

### setMetadata

```swift title="Declaration"
public mutating func setMetadata(_ value: USDAObject, forKey key: String)
```

Sets a metadata node for a field name.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(key: String) -> Value?
```

Returns the value for a field name.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

