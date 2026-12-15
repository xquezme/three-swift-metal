---
title: "TSWObjectStats"
sidebar_label: "TSWObjectStats"
description: "Public class TSWObjectStats in ThreeObjC."
---

```swift title="Declaration"
public class TSWObjectStats: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithUid:name:) public init(uid: String, name: String)
```

## Properties

### uid

```swift title="Declaration"
@objc public var uid: String
```

### cid

```swift title="Declaration"
@objc public var cid: String
```

### name

```swift title="Declaration"
@objc public var name: String
```

### timestamp

```swift title="Declaration"
@objc public var timestamp: Double
```

### cpu

```swift title="Declaration"
@objc public var cpu: Double
```

### gpu

```swift title="Declaration"
@objc public var gpu: Double
```

### fps

```swift title="Declaration"
@objc public var fps: Double
```

### gpuNotAvailable

```swift title="Declaration"
@objc public var gpuNotAvailable: Bool
```

### parent

```swift title="Declaration"
@objc public var parent: TSWInspectorStatsContainer?
```

### isRenderStats

```swift title="Declaration"
@objc public var isRenderStats: Bool
```

### isComputeStats

```swift title="Declaration"
@objc public var isComputeStats: Bool
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

