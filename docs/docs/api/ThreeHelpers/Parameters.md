---
title: "Parameters"
sidebar_label: "Parameters"
description: "The Parameters tab with inspector parameter groups."
---

```swift title="Declaration"
open class Parameters: InspectorTabBase
```

The Parameters tab with inspector parameter groups.

```js
const parameters = new Parameters( { builtin: true } );
const group = parameters.createGroup( 'Renderer' );
group.add( renderer, 'toneMapping' ).name( 'Tone Mapping' );
```

```swift
let parameters = Parameters(options: ParametersOptions(builtin: true))
let group = parameters.createGroup("Renderer")
group.addNumber(renderer, \.toneMappingExposure).name("Exposure")
```

## Initializers

### init

```swift title="Declaration"
public init(options: ParametersOptions = ParametersOptions())
```

Creates the Parameters tab.

## Properties

### paramList

```swift title="Declaration"
public let paramList: List
```

The parameter list.

### groups

```swift title="Declaration"
public var groups: [ParametersGroup] = []
```

The parameter groups.

## Methods

### createGroup

```swift title="Declaration"
public func createGroup(_ name: String) -> ParametersGroup
```

Creates a group and adds it to the list.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

