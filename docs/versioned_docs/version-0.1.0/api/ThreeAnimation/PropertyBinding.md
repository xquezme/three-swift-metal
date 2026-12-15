---
title: "PropertyBinding"
sidebar_label: "PropertyBinding"
description: "Holds a reference to a real property in the scene graph, used internally by"
---

```swift title="Declaration"
public final class PropertyBinding: PropertyBindingTarget
```

Holds a reference to a real property in the scene graph, used internally by
the animation mixer.

Swift has no dynamic property lookup, so bindings resolve a typed set of
known `Object3D`, `Material`, skeleton, and morph-target properties from
Three.js path strings. Arbitrary JavaScript property names are not supported.

```js
const binding = new THREE.PropertyBinding( mesh, '.material.opacity' );
binding.bind();
binding.setValue( [ 0.5 ], 0 );
```

```swift
let binding = PropertyBinding(mesh, ".material.opacity")
binding.bind()
binding.setValue([0.5], 0)
```

## Nested Types

### BindingType

```swift title="Declaration"
public enum BindingType: Int, Sendable, Hashable
```

How a binding reads and writes a value.

#### Enumeration Cases

##### direct

```swift title="Declaration"
case direct = 0
```

##### entireArray

```swift title="Declaration"
case entireArray = 1
```

##### arrayElement

```swift title="Declaration"
case arrayElement = 2
```

##### hasFromToArray

```swift title="Declaration"
case hasFromToArray = 3
```

### Versioning

```swift title="Declaration"
public enum Versioning: Int, Sendable, Hashable
```

Which invalidation flag is raised after writing a value.

#### Enumeration Cases

##### none

```swift title="Declaration"
case none = 0
```

##### needsUpdate

```swift title="Declaration"
case needsUpdate = 1
```

##### matrixWorldNeedsUpdate

```swift title="Declaration"
case matrixWorldNeedsUpdate = 2
```

### ParsedPath

```swift title="Declaration"
public struct ParsedPath: Sendable, Equatable, Hashable
```

A parsed track name.

#### Initializers

##### init

```swift title="Declaration"
public init(
    nodeName: String? = nil,
    objectName: String? = nil,
    objectIndex: String? = nil,
    propertyName: String,
    propertyIndex: String? = nil
)
```

#### Properties

##### nodeName

```swift title="Declaration"
public var nodeName: String?
```

The node name, or `nil` for the root node.

##### objectName

```swift title="Declaration"
public var objectName: String?
```

The intermediate object name, such as `material`, `materials`, or `bones`.

##### objectIndex

```swift title="Declaration"
public var objectIndex: String?
```

The object index or name.

##### propertyName

```swift title="Declaration"
public var propertyName: String
```

The property name.

##### propertyIndex

```swift title="Declaration"
public var propertyIndex: String?
```

The property index or component name.

### Composite

```swift title="Declaration"
public final class Composite: PropertyBindingTarget
```

A binding over all objects in an `AnimationObjectGroup`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    _ targetGroup: AnimationObjectGroup,
    _ path: String,
    _ parsedPath: ParsedPath? = nil
)
```

#### Properties

##### path

```swift title="Declaration"
public let path: String
```

The property path.

##### parsedPath

```swift title="Declaration"
public let parsedPath: ParsedPath
```

The parsed property path.

##### rootNode

```swift title="Declaration"
public var rootNode: any AnimationRoot
```

The root group for this binding.

#### Methods

##### getValue

```swift title="Declaration"
public func getValue(_ buffer: inout [Float], _ offset: Int)
```

##### setValue

```swift title="Declaration"
public func setValue(_ buffer: [Float], _ offset: Int)
```

##### bind

```swift title="Declaration"
public func bind()
```

##### unbind

```swift title="Declaration"
public func unbind()
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ rootNode: any AnimationRoot,
    _ path: String,
    _ parsedPath: ParsedPath? = nil
)
```

Creates a new property binding.

## Properties

### path

```swift title="Declaration"
public let path: String
```

The property path.

### parsedPath

```swift title="Declaration"
public let parsedPath: ParsedPath
```

The parsed property path.

### node

```swift title="Declaration"
public var node: Object3D?
```

The object that owns the animated property.

### rootNode

```swift title="Declaration"
public let rootNode: any AnimationRoot
```

The root node.

### targetObject

```swift title="Declaration"
public internal(set) var targetObject: AnyObject?
```

The resolved object owning the property, when a binding is active.

### bindingType

```swift title="Declaration"
public internal(set) var bindingType: BindingType = .direct
```

How the bound property is accessed.

### versioning

```swift title="Declaration"
public internal(set) var versioning: Versioning = .none
```

Which invalidation flag is raised after writing a value.

### propertyName

```swift title="Declaration"
public internal(set) var propertyName: String?
```

The resolved property name, when the property is bound directly.

## Methods

### create

```swift title="Declaration"
public static func create(
    _ root: any AnimationRoot,
    _ path: String,
    _ parsedPath: ParsedPath? = nil
) -> any PropertyBindingTarget
```

Creates a property binding or composite binding for the given root.

### sanitizeNodeName

```swift title="Declaration"
public static func sanitizeNodeName(_ name: String) -> String
```

Replaces whitespace with underscores and strips reserved characters.

### parseTrackName

```swift title="Declaration"
public static func parseTrackName(_ trackName: String) throws -> ParsedPath
```

Parses a Three.js track name into its path components.

### findNode

```swift title="Declaration"
public static func findNode(_ root: Object3D, _ nodeName: String?) -> Object3D?
```

Searches for a node in the hierarchy of the given root object.

### getValue

```swift title="Declaration"
public func getValue(_ buffer: inout [Float], _ offset: Int)
```

Reads the current value into the buffer.

### setValue

```swift title="Declaration"
public func setValue(_ buffer: [Float], _ offset: Int)
```

Writes the value from the buffer.

### bind

```swift title="Declaration"
public func bind()
```

Resolves the target property and prepares its accessors.

### unbind

```swift title="Declaration"
public func unbind()
```

Releases the bound property.

Defined in `Sources/ThreeAnimation/PropertyBinding.swift` and module `ThreeAnimation`.

