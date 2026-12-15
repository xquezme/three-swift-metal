---
title: "MaterialXLog"
sidebar_label: "MaterialXLog"
description: "Collects MaterialX loader diagnostics."
---

```swift title="Declaration"
public final class MaterialXLog
```

Collects MaterialX loader diagnostics.

```js
const log = new MaterialXLog();
log.add( MaterialXLogCodes.MISSING_MATERIAL, 'Missing material' );
```

```swift
let log = MaterialXLog()
log.add(MaterialXLogCodes.missingMaterial, "Missing material")
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### entries

```swift title="Declaration"
public private(set) var entries: [MaterialXLogEntry] = []
```

### errors

```swift title="Declaration"
public var errors: [MaterialXLogEntry]
```

### warnings

```swift title="Declaration"
public var warnings: [MaterialXLogEntry]
```

## Methods

### add

```swift title="Declaration"
public func add(_ code: MaterialXLogCode, message: String, nodeName: String? = nil)
```

Appends a diagnostic entry for the given code.

### add (2)

```swift title="Declaration"
public func add(codeName: String, message: String, nodeName: String? = nil)
```

Appends a diagnostic entry by named code.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXLog.swift` and module `ThreeLoaders`.

