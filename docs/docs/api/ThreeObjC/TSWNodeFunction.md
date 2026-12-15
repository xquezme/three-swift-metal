---
title: "TSWNodeFunction"
sidebar_label: "TSWNodeFunction"
description: "Public class TSWNodeFunction in ThreeObjC."
---

```swift title="Declaration"
public class TSWNodeFunction: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(type: String, inputs: [TSWNodeFunctionInput], name: String, precision: String)
```

### init (2)

```swift title="Declaration"
public convenience init(type: String, inputs: [TSWNodeFunctionInput])
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### inputs

```swift title="Declaration"
@objc public var inputs: [TSWNodeFunctionInput]
```

### name

```swift title="Declaration"
@objc public var name: String
```

### precision

```swift title="Declaration"
@objc public var precision: String
```

## Methods

### getCode

```swift title="Declaration"
@objc(getCodeWithName:) public func getCode(_ name: String) -> String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

