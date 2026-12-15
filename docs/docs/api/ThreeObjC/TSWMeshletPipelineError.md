---
title: "TSWMeshletPipelineError"
sidebar_label: "TSWMeshletPipelineError"
description: "Public class TSWMeshletPipelineError in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletPipelineError: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithInvalidIndex:) public convenience init(invalidIndex: Int)
```

### init (3)

```swift title="Declaration"
@objc(initWithInvalidConfiguration:) public convenience init(invalidConfiguration: String)
```

### init (4)

```swift title="Declaration"
@objc(initWithTooManyInstances:) public convenience init(tooManyInstances: Int)
```

## Properties

### missingPosition

```swift title="Declaration"
@objc public static var missingPosition: TSWMeshletPipelineError
```

### missingNormal

```swift title="Declaration"
@objc public static var missingNormal: TSWMeshletPipelineError
```

### invalidGroup

```swift title="Declaration"
@objc public static var invalidGroup: TSWMeshletPipelineError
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

