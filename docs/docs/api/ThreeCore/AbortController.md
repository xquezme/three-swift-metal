---
title: "AbortController"
sidebar_label: "AbortController"
description: "A controller that can abort loader requests."
---

```swift title="Declaration"
public final class AbortController
```

A controller that can abort loader requests.

```js
const controller = new AbortController();
controller.abort();
```

```swift
let controller = AbortController()
controller.abort()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### signal

```swift title="Declaration"
public let signal = AbortSignal()
```

The cancellation signal of this controller.

## Methods

### abort

```swift title="Declaration"
public func abort()
```

Aborts requests associated with the controller's signal.

Defined in `Sources/ThreeCore/Core/LoadingManager.swift` and module `ThreeCore`.

