---
title: "MaterialXNodeLibrary"
sidebar_label: "MaterialXNodeLibrary"
description: "The MaterialX standard node library."
---

```swift title="Declaration"
public enum MaterialXNodeLibrary
```

The MaterialX standard node library.

The library maps MaterialX node categories to conversion closures and their
ordered input parameter names.

```js
const entry = MtlXLibrary.hsvadjust;
const node = entry.nodeFunc( inNode, amount, nodeX );
```

```swift
let entry = MaterialXNodeLibrary.MtlXLibrary["hsvadjust"]
let node = entry?.nodeFunc([inNode, amount], nodeX)
```

## Properties

### elements

```swift title="Declaration"
public static let elements: [MaterialXLibraryNode] = [
    mxLibraryNode("add", ["in1", "in2"])
```

All node library entries in declaration order.

```js
for ( const entry of MXElements ) { }
```

```swift
for entry in MaterialXNodeLibrary.elements { }
```

### MtlXLibrary

```swift title="Declaration"
public static let MtlXLibrary: [String: MaterialXLibraryNode] =
```

The node library keyed by MaterialX node category.

```js
const entry = MtlXLibrary.checkerboard;
```

```swift
let entry = MaterialXNodeLibrary.MtlXLibrary["checkerboard"]
```

### mtlXLibrary

```swift title="Declaration"
public static var mtlXLibrary: [String: MaterialXLibraryNode]
```

The node library keyed by MaterialX node category.

```js
MtlXLibrary.circle;
```

```swift
MaterialXNodeLibrary.mtlXLibrary["circle"]
```

## Methods

### install

```swift title="Declaration"
public static func install(in context: MaterialXCompileContext)
```

Installs the standard library into a compile context.

```js
compileContext.nodeLibrary = MtlXLibrary;
```

```swift
MaterialXNodeLibrary.install(in: context)
```

### install (2)

```swift title="Declaration"
public static func install(in document: MaterialXDocument)
```

Installs the standard library into a MaterialX document.

```js
document.compileContext.nodeLibrary = MtlXLibrary;
```

```swift
MaterialXNodeLibrary.install(in: document)
```

### makeCompileContext

```swift title="Declaration"
public static func makeCompileContext(uvSpace: String = "bottom-left") -> MaterialXCompileContext
```

Creates a compile context that uses the standard library.

```js
const context = { nodeLibrary: MtlXLibrary };
```

```swift
let context = MaterialXNodeLibrary.makeCompileContext(uvSpace: "top-left")
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXNodeLibrary.swift` and module `ThreeLoaders`.

