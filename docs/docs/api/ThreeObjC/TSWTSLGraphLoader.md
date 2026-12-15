---
title: "TSWTSLGraphLoader"
sidebar_label: "TSWTSLGraphLoader"
description: "Public class TSWTSLGraphLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWTSLGraphLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithManager:) public init(_ manager: TSWLoadingManager?)
```

## Properties

### manager

```swift title="Declaration"
@objc public var manager: TSWLoadingManager
```

### path

```swift title="Declaration"
@objc public var path: String
```

### requestHeader

```swift title="Declaration"
@objc public var requestHeader: [String: String]
```

### hasGraphs

```swift title="Declaration"
@objc public static var hasGraphs: Bool
```

## Methods

### setPath

```swift title="Declaration"
@objc(setPath2:) @discardableResult public func setPath(_ path: String) -> TSWTSLGraphLoader
```

### setRequestHeader

```swift title="Declaration"
@objc(setRequestHeader2:) @discardableResult public func setRequestHeader(
    _ headers: [String: String]
) -> TSWTSLGraphLoader
```

### abort

```swift title="Declaration"
@objc(abort) @discardableResult public func abort() -> TSWTSLGraphLoader
```

### getCodes

```swift title="Declaration"
@objc(getCodes) public static func getCodes() -> [String: Any]
```

### setCodes

```swift title="Declaration"
@objc(setCodes:) public static func setCodes(_ codes: [String: Any])
```

### setGraph

```swift title="Declaration"
@objc(setGraph:graphData:) public static func setGraph(_ graphId: String, _ graphData: Any)
```

### getGraph

```swift title="Declaration"
@objc(getGraph:) public static func getGraph(_ graphId: String) -> Any?
```

### deleteGraph

```swift title="Declaration"
@objc(deleteGraph:) public static func deleteGraph(_ graphId: String)
```

### clearGraphs

```swift title="Declaration"
@objc(clearGraphs) public static func clearGraphs()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

