---
title: "LoftGeometry"
sidebar_label: "LoftGeometry"
description: "A geometry created by lofting a surface through cross sections."
---

```swift title="Declaration"
public final class LoftGeometry: BufferGeometry
```

A geometry created by lofting a surface through cross sections.

```js
const geometry = new LoftGeometry( sections, { capStart: true, capEnd: true } );
```

```swift
let geometry = LoftGeometry(sections, Options(capStart: true, capEnd: true))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

The loft options.

#### Properties

##### closed

```swift title="Declaration"
public var closed: Bool
```

Whether each section is a closed ring.

##### capStart

```swift title="Declaration"
public var capStart: Bool
```

Whether the first section is capped.

##### capEnd

```swift title="Declaration"
public var capEnd: Bool
```

Whether the last section is capped.

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Properties

##### sections

```swift title="Declaration"
public var sections: [[Vector3]]
```

The cross sections used to generate the loft.

##### closed

```swift title="Declaration"
public var closed: Bool
```

Whether each section is a closed ring.

##### capStart

```swift title="Declaration"
public var capStart: Bool
```

Whether the first section is capped.

##### capEnd

```swift title="Declaration"
public var capEnd: Bool
```

Whether the last section is capped.

## Initializers

### init

```swift title="Declaration"
public init(_ sections: [[Vector3]] = [], _ options: Options = Options())
```

Creates a loft geometry from ordered cross sections.

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> LoftGeometry
```

Defined in `Sources/ThreeGeometries/Extrude/LoftGeometry.swift` and module `ThreeGeometries`.

