---
title: "TSWCache"
sidebar_label: "TSWCache"
description: "Public class TSWCache in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCache: NSObject
```

## Properties

### enabled

```swift title="Declaration"
@objc public static var enabled: Bool
```

### fileCount

```swift title="Declaration"
@objc public static var fileCount: Int
```

## Methods

### add

```swift title="Declaration"
@objc(addKey:file:) public static func add(_ key: String, file: Any)
```

### get

```swift title="Declaration"
@objc(get:) public static func get(_ key: String) -> Any?
```

### remove

```swift title="Declaration"
@objc(remove:) public static func remove(_ key: String)
```

### clear

```swift title="Declaration"
@objc public static func clear()
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

