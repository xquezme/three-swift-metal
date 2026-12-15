---
title: "TSWConsoleFunction"
sidebar_label: "TSWConsoleFunction"
description: "Public class TSWConsoleFunction in ThreeObjC."
---

```swift title="Declaration"
public final class TSWConsoleFunction: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(handler: @escaping @Sendable (String, String) -> Void)
```

## Methods

### invoke

```swift title="Declaration"
public func invoke(_ method: String, message: String)
```

### installConsoleFunction

```swift title="Declaration"
public static func installConsoleFunction(_ function: TSWConsoleFunction?)
```

### currentConsoleFunction

```swift title="Declaration"
@objc public static func currentConsoleFunction() -> TSWConsoleFunction?
```

### uninstallConsoleFunction

```swift title="Declaration"
@objc public static func uninstallConsoleFunction()
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

