---
title: "TSWColladaParserUtils"
sidebar_label: "TSWColladaParserUtils"
description: "Public class TSWColladaParserUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaParserUtils: NSObject
```

## Methods

### parseStrings

```swift title="Declaration"
@objc(parseStrings:) public static func parseStrings(_ text: String) -> [String]
```

### parseId

```swift title="Declaration"
@objc(parseId:) public static func parseId(_ text: String) -> String
```

### parseFloats

```swift title="Declaration"
@objc(parseFloats:) public static func parseFloats(_ text: String) -> [CGFloat]
```

### parseInts

```swift title="Declaration"
@objc(parseInts:) public static func parseInts(_ text: String) -> [Int]
```

### getElementsByTagName

```swift title="Declaration"
@objc(getElementsByTagName:name:) public static func getElementsByTagName(
    _ xml: TSWXMLNode,
    _ name: String,
) -> [TSWXMLNode]
```

Defined in `Sources/ThreeObjC/Loaders/TSWColladaParserUtils.swift` and module `ThreeObjC`.

