---
title: "XRButtonSession"
sidebar_label: "XRButtonSession"
description: "A native session controlled by a native XR button."
---

```swift title="Declaration"
public final class XRButtonSession
```

A native session controlled by a native XR button.

Call `end()` when the application stops the native session. The button resets its label.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### onEnded

```swift title="Declaration"
public var onEnded: (() -> Void)?
```

Called when the session ends.

### isEnded

```swift title="Declaration"
public private(set) var isEnded = false
```

Whether the session has ended.

## Methods

### end

```swift title="Declaration"
public func end()
```

Ends the session and notifies the button.

Defined in `Sources/ThreeLoaders/XR/XRButtons.swift` and module `ThreeLoaders`.

