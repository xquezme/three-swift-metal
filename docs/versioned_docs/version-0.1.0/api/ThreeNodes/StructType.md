---
title: "StructType"
sidebar_label: "StructType"
description: "Describes a generated structure type."
---

```swift title="Declaration"
public final class StructType
```

Describes a generated structure type.

## Nested Types

### StructMember

```swift title="Declaration"
public struct StructMember: Sendable, Equatable
```

A structure member.

#### Initializers

##### init

```swift title="Declaration"
public init(name: String, type: String)
```

Creates a structure member.

#### Properties

##### name

```swift title="Declaration"
public var name: String
```

The member name.

##### type

```swift title="Declaration"
public var type: String
```

The member type.

## Initializers

### init

```swift title="Declaration"
public init(name: String, members: [StructMember], output: Bool = false)
```

Creates a structure type.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The structure name.

### members

```swift title="Declaration"
public var members: [StructMember]
```

The member names and types.

### output

```swift title="Declaration"
public var output: Bool
```

Whether the structure is used as an output structure.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

