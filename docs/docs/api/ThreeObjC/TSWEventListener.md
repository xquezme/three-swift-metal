---
title: "TSWEventListener"
sidebar_label: "TSWEventListener"
description: "Public class TSWEventListener in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEventListener: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(handler: @escaping (TSWEvent) -> Void)
```

## Methods

### invoke

```swift title="Declaration"
public func invoke(_ event: TSWEvent)
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

