---
title: "TSWUSDAObject"
sidebar_label: "TSWUSDAObject"
description: "Public class TSWUSDAObject in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUSDAObject: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### keys

```swift title="Declaration"
@objc public var keys: [String]
```

### metadataKeys

```swift title="Declaration"
@objc public var metadataKeys: [String]
```

## Methods

### string

```swift title="Declaration"
@objc(stringForKey:) public func string(forKey key: String) -> String?
```

### object

```swift title="Declaration"
@objc(objectForKey:) public func object(forKey key: String) -> TSWUSDAObject?
```

### metadata

```swift title="Declaration"
@objc(metadataForKey:) public func metadata(forKey key: String) -> TSWUSDAObject?
```

### setString

```swift title="Declaration"
@objc(setString:forKey:) public func setString(_ string: String, forKey key: String)
```

### setObject

```swift title="Declaration"
@objc(setObject:forKey:) public func setObject(_ object: TSWUSDAObject, forKey key: String)
```

### setMetadata

```swift title="Declaration"
@objc(setMetadata:forKey:) public func setMetadata(_ metadata: TSWUSDAObject, forKey key: String)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

