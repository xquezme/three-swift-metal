---
title: "TSWMaterialXLog"
sidebar_label: "TSWMaterialXLog"
description: "Public class TSWMaterialXLog in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXLog: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### entryCount

```swift title="Declaration"
@objc public var entryCount: Int
```

### errorCount

```swift title="Declaration"
@objc public var errorCount: Int
```

### warningCount

```swift title="Declaration"
@objc public var warningCount: Int
```

### entries

```swift title="Declaration"
@objc public var entries: [TSWMaterialXLogEntry]
```

### errors

```swift title="Declaration"
@objc public var errors: [TSWMaterialXLogEntry]
```

### warnings

```swift title="Declaration"
@objc public var warnings: [TSWMaterialXLogEntry]
```

### missingMaterialCode

```swift title="Declaration"
@objc public static var missingMaterialCode: String
```

### textureLoadFailedCode

```swift title="Declaration"
@objc public static var textureLoadFailedCode: String
```

## Methods

### add

```swift title="Declaration"
@objc(addCodeName:message:nodeName:) public func add(codeName: String, message: String, nodeName: String?)
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXLog.swift` and module `ThreeObjC`.

