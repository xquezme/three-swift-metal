---
title: "PropertyBindingTarget"
sidebar_label: "PropertyBindingTarget"
description: "A target that can read and write animated values for a property path."
---

```swift title="Declaration"
public protocol PropertyBindingTarget: AnyObject
```

A target that can read and write animated values for a property path.

## Properties

### path

```swift title="Declaration"
var path: String
```

The property path.

### parsedPath

```swift title="Declaration"
var parsedPath: PropertyBinding.ParsedPath
```

The parsed property path.

### rootNode

```swift title="Declaration"
var rootNode: any AnimationRoot
```

The root node for this binding.

## Methods

### getValue

```swift title="Declaration"
func getValue(_ buffer: inout [CGFloat], _ offset: Int)
```

Reads the current values into the buffer at the given offset.

### setValue

```swift title="Declaration"
func setValue(_ buffer: [CGFloat], _ offset: Int)
```

Writes the values from the buffer at the given offset.

### bind

```swift title="Declaration"
func bind()
```

Resolves the target property.

### unbind

```swift title="Declaration"
func unbind()
```

Releases the target property.

Defined in `Sources/ThreeAnimation/Mixer/PropertyBinding.swift` and module `ThreeAnimation`.

