---
title: "LUT3DStyle"
sidebar_label: "LUT3DStyle"
description: "The style definitions for the color grading interface."
---

```swift title="Declaration"
public enum LUT3DStyle
```

The style definitions for the color grading interface.

```js
LUT3DStyle.init( nonce );
```

```swift
LUT3DStyle.initialize(nonce: nonce)
```

## Properties

### isInitialized

```swift title="Declaration"
public private(set) static var isInitialized = false
```

Whether the style was initialized.

### nonce

```swift title="Declaration"
public private(set) static var nonce: String?
```

The content security policy nonce passed on first initialization.

### cssText

```swift title="Declaration"
public static let cssText: String = #"""
    @scope (.lut-container) {
```

The stylesheet text for the color grading interface.

## Methods

### initialize

```swift title="Declaration"
public static func initialize(nonce: String? = nil)
```

Initializes the style once and stores the optional nonce.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

