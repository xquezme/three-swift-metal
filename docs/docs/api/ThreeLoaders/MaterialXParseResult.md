---
title: "MaterialXParseResult"
sidebar_label: "MaterialXParseResult"
description: "The result of parsing a MaterialX document."
---

```swift title="Declaration"
public struct MaterialXParseResult
```

The result of parsing a MaterialX document.

## Properties

### materials

```swift title="Declaration"
public var materials: [String: NodeMaterial]
```

Materials keyed by material name.

### log

```swift title="Declaration"
public var log: [MaterialXLogEntry]
```

All diagnostic log entries.

### errors

```swift title="Declaration"
public var errors: [MaterialXLogEntry]
```

Error log entries.

### warnings

```swift title="Declaration"
public var warnings: [MaterialXLogEntry]
```

Warning log entries.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXDocument.swift` and module `ThreeLoaders`.

