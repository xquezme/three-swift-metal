---
title: "PersonGenerator"
sidebar_label: "PersonGenerator"
description: "Generates instanced city pedestrians in walk and stand poses."
---

```swift title="Declaration"
public final class PersonGenerator
```

Generates instanced city pedestrians in walk and stand poses.

```js
const people = new PersonGenerator().build( placements );
```

```swift
let people = PersonGenerator().build(placements)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Generator parameters.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### height

```swift title="Declaration"
public var height: CGFloat = 1.75
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options = Options())
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### parameters

```swift title="Declaration"
public var parameters: Options
```

### material

```swift title="Declaration"
public var material: Material?
```

### geometries

```swift title="Declaration"
public var geometries: [String: BufferGeometry]?
```

### mesh

```swift title="Declaration"
public var mesh: Group?
```

## Methods

### setHeight

```swift title="Declaration"
@discardableResult public func setHeight(_ value: CGFloat) -> PersonGenerator
```

### build

```swift title="Declaration"
public func build(_ placements: [Matrix4]) -> Group
```

Builds or updates pedestrian instances for the given placements.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated geometry, material, and mesh resources.

Defined in `Sources/ThreeHelpers/Generators/PersonGenerator.swift` and module `ThreeHelpers`.

