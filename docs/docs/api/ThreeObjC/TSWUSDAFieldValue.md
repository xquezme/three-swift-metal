---
title: "TSWUSDAFieldValue"
sidebar_label: "TSWUSDAFieldValue"
description: "Public class TSWUSDAFieldValue in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUSDAFieldValue: NSObject
```

## Properties

### kind

```swift title="Declaration"
@objc public var kind: Int
```

### isDefined

```swift title="Declaration"
@objc public var isDefined: Bool
```

### stringValue

```swift title="Declaration"
@objc public var stringValue: String?
```

### numberValue

```swift title="Declaration"
@objc public var numberValue: NSNumber?
```

### boolValue

```swift title="Declaration"
@objc public var boolValue: NSNumber?
```

### arrayValue

```swift title="Declaration"
@objc public var arrayValue: [TSWUSDAFieldValue]?
```

### objectValue

```swift title="Declaration"
@objc public var objectValue: [String: TSWUSDAFieldValue]?
```

## Methods

### undefinedValue

```swift title="Declaration"
@objc public static func undefinedValue() -> TSWUSDAFieldValue
```

### nullValue

```swift title="Declaration"
@objc public static func nullValue() -> TSWUSDAFieldValue
```

### string

```swift title="Declaration"
@objc(stringWithValue:) public static func string(_ value: String) -> TSWUSDAFieldValue
```

### number

```swift title="Declaration"
@objc(numberWithValue:) public static func number(_ value: Double) -> TSWUSDAFieldValue
```

### bool

```swift title="Declaration"
@objc(boolWithValue:) public static func bool(_ value: Bool) -> TSWUSDAFieldValue
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

