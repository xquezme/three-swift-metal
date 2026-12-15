---
title: "TSWInspectorStackTrace"
sidebar_label: "TSWInspectorStackTrace"
description: "Public class TSWInspectorStackTrace in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorStackTrace: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithFrames:) public init(frames: [String])
```

### init (2)

```swift title="Declaration"
@objc(initWithText:) public init(_ text: String)
```

## Properties

### isStackTrace

```swift title="Declaration"
@objc public var isStackTrace: Bool
```

### frames

```swift title="Declaration"
@objc public var frames: [String]
```

## Methods

### getError

```swift title="Declaration"
@objc(getError:) public func getError(_ message: String) -> String
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

