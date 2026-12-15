---
title: "TSWNRRDLoaderError"
sidebar_label: "TSWNRRDLoaderError"
description: "Public class TSWNRRDLoaderError in ThreeObjC."
---

```swift title="Declaration"
public class TSWNRRDLoaderError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMissingField:) public convenience init(missingField: String)
```

### init (3)

```swift title="Declaration"
@objc(initWithUnsupportedEncoding:) public convenience init(unsupportedEncoding: String)
```

### init (4)

```swift title="Declaration"
@objc(initWithUnsupportedType:) public convenience init(unsupportedType: String)
```

## Properties

### invalidHeader

```swift title="Declaration"
@objc public static var invalidHeader: TSWNRRDLoaderError
```

### invalidDimensions

```swift title="Declaration"
@objc public static var invalidDimensions: TSWNRRDLoaderError
```

### invalidData

```swift title="Declaration"
@objc public static var invalidData: TSWNRRDLoaderError
```

### localizedDescription

```swift title="Declaration"
@objc public var localizedDescription: String
```

### errorDescription

```swift title="Declaration"
@objc public var errorDescription: String?
```

### nsError

```swift title="Declaration"
@objc public var nsError: NSError
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

