---
title: "XRButtonElement"
sidebar_label: "XRButtonElement"
description: "A native platform button view controlled by the XR button helpers."
---

```swift title="Declaration"
public final class XRButtonElement
```

A native platform button view controlled by the XR button helpers.

On macOS this wraps an `NSButton`; on iOS it wraps a `UIButton`. On other Apple platforms
the element stores the title and click handler without a native control.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### title

```swift title="Declaration"
public var title: String = ""
```

The displayed button text.

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether the button responds to clicks.

### opacity

```swift title="Declaration"
public var opacity: CGFloat = 0.5
```

Button opacity in the range 0...1.

### nativeButton

```swift title="Declaration"
public private(set) var nativeButton: AnyObject?
```

The most recently created platform button view, when available.

## Methods

### click

```swift title="Declaration"
public func click()
```

Simulates a button click.

Defined in `Sources/ThreeLoaders/XR/XRButtons.swift` and module `ThreeLoaders`.

