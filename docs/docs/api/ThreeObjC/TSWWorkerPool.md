---
title: "TSWWorkerPool"
sidebar_label: "TSWWorkerPool"
description: "Public class TSWWorkerPool in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWorkerPool: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(pool: Int)
```

## Properties

### workerLimit

```swift title="Declaration"
@objc public var workerLimit: Int
```

## Methods

### setWorkerCreator

```swift title="Declaration"
public func setWorkerCreator(_ handler: @escaping @Sendable (Data) -> Data)
```

### postMessage

```swift title="Declaration"
public func postMessage(_ data: Data, completion: @escaping @Sendable (Data?, NSError?) -> Void)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Core/TSWWorkerPool.swift` and module `ThreeObjC`.

