---
title: "SpecType"
sidebar_label: "SpecType"
description: "Spec types shared by the USD parsers and composer."
---

```swift title="Declaration"
public enum SpecType: Int, Sendable, Equatable, CaseIterable
```

Spec types shared by the USD parsers and composer.

## Enumeration Cases

### unknown

```swift title="Declaration"
case unknown = 0
```

An unknown spec type.

### attribute

```swift title="Declaration"
case attribute = 1
```

An attribute spec.

### connection

```swift title="Declaration"
case connection = 2
```

A connection spec.

### expression

```swift title="Declaration"
case expression = 3
```

An expression spec.

### mapper

```swift title="Declaration"
case mapper = 4
```

A mapper spec.

### mapperArg

```swift title="Declaration"
case mapperArg = 5
```

A mapper argument spec.

### prim

```swift title="Declaration"
case prim = 6
```

A prim spec.

### pseudoRoot

```swift title="Declaration"
case pseudoRoot = 7
```

A pseudo-root spec.

### relationship

```swift title="Declaration"
case relationship = 8
```

A relationship spec.

### relationshipTarget

```swift title="Declaration"
case relationshipTarget = 9
```

A relationship target spec.

### variant

```swift title="Declaration"
case variant = 10
```

A variant spec.

### variantSet

```swift title="Declaration"
case variantSet = 11
```

A variant set spec.

Defined in `Sources/ThreeLoaders/Models/USDAParser.swift` and module `ThreeLoaders`.

