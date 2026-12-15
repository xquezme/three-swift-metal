---
title: "WorkerPool"
sidebar_label: "WorkerPool"
description: "A native Swift task pool that limits concurrent asynchronous work."
---

```swift title="Declaration"
public final class WorkerPool
```

A native Swift task pool that limits concurrent asynchronous work.

```js
const pool = new WorkerPool( 4 );
await pool.postMessage( payload );
```

```swift
let pool = WorkerPool(pool: 4)
let result = try await pool.postMessage(payload)
```

## Initializers

### init

```swift title="Declaration"
public init(pool: Int = 4)
```

Creates a worker pool with the given worker limit.

## Properties

### pool

```swift title="Declaration"
public var pool: Int
```

The maximum number of concurrent tasks. Defaults to `4`.

### queue

```swift title="Declaration"
public var queue: Int = 0
```

The number of queued jobs waiting for a free slot.

## Methods

### setWorkerCreator

```swift title="Declaration"
public func setWorkerCreator(_ creator: @escaping @Sendable (Data) async throws -> Data)
```

Sets the asynchronous worker function that processes each message.

### setWorkerLimit

```swift title="Declaration"
public func setWorkerLimit(_ pool: Int)
```

Sets the maximum number of concurrent workers.

### postMessage

```swift title="Declaration"
public func postMessage(_ msg: Data) async throws -> Data
```

Sends a message to an idle worker and returns its result.

### dispose

```swift title="Declaration"
public func dispose()
```

Cancels pending work and clears queued jobs.

Defined in `Sources/ThreeCore/Utilities/WorkerPool.swift` and module `ThreeCore`.

