---
title: "TSWWebGLNodeFogNode"
sidebar_label: "TSWWebGLNodeFogNode"
description: "Public class TSWWebGLNodeFogNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeFogNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(kind: String, color: TSWColor, near: CGFloat, far: CGFloat, density: CGFloat)
```

## Properties

### linear

```swift title="Declaration"
@objc public static let linear = WebGLNodeFogNode.Kind.linear.rawValue
```

### exp2

```swift title="Declaration"
@objc public static let exp2 = WebGLNodeFogNode.Kind.exp2.rawValue
```

### kind

```swift title="Declaration"
@objc public var kind: String
```

### colorUniform

```swift title="Declaration"
@objc public var colorUniform: TSWUniformNode
```

### nearUniform

```swift title="Declaration"
@objc public var nearUniform: TSWUniformNode
```

### farUniform

```swift title="Declaration"
@objc public var farUniform: TSWUniformNode
```

### densityUniform

```swift title="Declaration"
@objc public var densityUniform: TSWUniformNode
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### near

```swift title="Declaration"
@objc public var near: CGFloat
```

### far

```swift title="Declaration"
@objc public var far: CGFloat
```

### density

```swift title="Declaration"
@objc public var density: CGFloat
```

## Methods

### setValues

```swift title="Declaration"
public func setValues(color: TSWColor, near: CGFloat, far: CGFloat, density: CGFloat)
```

### apply

```swift title="Declaration"
public func apply(to baseSnippet: String, builder: TSWNodeBuilder) -> String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

