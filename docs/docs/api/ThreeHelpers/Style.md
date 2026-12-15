---
title: "Style"
sidebar_label: "Style"
description: "The style tokens and stylesheet for the inspector interface."
---

```swift title="Declaration"
public enum Style
```

The style tokens and stylesheet for the inspector interface.

```js
Style.init( container, nonce );
```

```swift
Style.initialize(container: container, nonce: nonce)
```

## Properties

### revision

```swift title="Declaration"
public static let revision = "187"
/// The profiler background color.
```

The inspector storage and style revision.

### profilerBackground

```swift title="Declaration"
public static let profilerBackground = "#1e1e24f5"
/// The profiler header background color.
```

### profilerHeaderBackground

```swift title="Declaration"
public static let profilerHeaderBackground = "#2a2a33aa"
/// The profiler header color.
```

### profilerHeader

```swift title="Declaration"
public static let profilerHeader = "#2a2a33"
/// The profiler border color.
```

### profilerBorder

```swift title="Declaration"
public static let profilerBorder = "#4a4a5a"
/// The primary text color.
```

### textPrimary

```swift title="Declaration"
public static let textPrimary = "#e0e0e0"
/// The secondary text color.
```

### textSecondary

```swift title="Declaration"
public static let textSecondary = "#9a9aab"
/// The accent color.
```

### colorAccent

```swift title="Declaration"
public static let colorAccent = "#00aaff"
/// The green status color.
```

### colorGreen

```swift title="Declaration"
public static let colorGreen = "#4caf50"
/// The yellow status color.
```

### colorYellow

```swift title="Declaration"
public static let colorYellow = "#ffc107"
/// The red status color.
```

### colorRed

```swift title="Declaration"
public static let colorRed = "#f44336"
/// The FPS graph color.
```

### colorFPS

```swift title="Declaration"
public static let colorFPS = "rgb(63, 81, 181)"
/// The call count graph color.
```

### colorCall

```swift title="Declaration"
public static let colorCall = "rgba(255, 185, 34, 1)"
/// The UI font family.
```

### fontFamily

```swift title="Declaration"
public static let fontFamily = "'Segoe UI', Tahoma, Geneva, Verdana, sans-serif"
/// The monospace font family.
```

### fontMono

```swift title="Declaration"
public static let fontMono = "'Courier New', Courier, monospace"
```

### cssVariables

```swift title="Declaration"
public static let cssVariables: [String: String] = [
    "--profiler-background": profilerBackground,
    "--profiler-header-background": profilerHeaderBackground,
    "--profiler-header": profilerHeader,
    "--profiler-border": profilerBorder,
    "--text-primary": textPrimary,
    "--text-secondary": textSecondary,
    "--color-accent": colorAccent,
    "--color-green": colorGreen,
    "--color-yellow": colorYellow,
    "--color-red": colorRed,
    "--color-fps": colorFPS,
    "--color-call": colorCall,
    "--font-family": fontFamily,
    "--font-mono": fontMono,
]
```

The CSS custom property values.

### isInitialized

```swift title="Declaration"
public private(set) static var isInitialized = false
```

Whether the style was initialized.

### nonce

```swift title="Declaration"
public private(set) static var nonce: String?
```

The content security policy nonce passed at initialization.

### cssText

```swift title="Declaration"
public static var cssText: String
```

Returns the stylesheet text.

## Methods

### initialize

```swift title="Declaration"
public static func initialize(container: AnyObject? = nil, nonce: String? = nil) -> String
```

Initializes the style and returns the stylesheet text.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

