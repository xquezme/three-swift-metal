---
title: "FileLoader"
sidebar_label: "FileLoader"
description: "Loads arbitrary resources from local files or HTTP(S) endpoints."
---

```swift title="Declaration"
open class FileLoader: Loader
```

Loads arbitrary resources from local files or HTTP(S) endpoints.

`FileLoader` replaces the browser Fetch API with `URLSession` and Foundation
file reads. It supports response types `""`/`"text"`, `"arraybuffer"`,
`"json"`, and `"blob"` (mapped to `Data`). `"document"` is not available
without a DOM.

```js
const loader = new THREE.FileLoader();
const data = await loader.loadAsync( 'example.txt' );
```

```swift
let loader = FileLoader()
let data = try await loader.loadAsync("example.txt") as? String
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### mimeType

```swift title="Declaration"
public var mimeType: String = ""
```

The expected MIME type used to select a text encoding.

### responseType

```swift title="Declaration"
public var responseType: String = ""
```

The expected response type.

Supported values are `""`, `"text"`, `"arraybuffer"`, `"json"`, and
`"blob"`. `"document"` is reported as not applicable.

## Methods

### load

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading the given URL and passes the decoded response to `onLoad`.

```js
loader.load( 'example.txt', ( text ) => console.log( text ) );
```

```swift
loader.load("example.txt") { text in
    print(text as? String ?? "")
}
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads the given URL asynchronously and returns the decoded response.

```js
const text = await loader.loadAsync( 'example.txt', onProgress );
```

```swift
let text = try await loader.loadAsync("example.txt") as? String
```

### setResponseType

```swift title="Declaration"
public func setResponseType(_ value: String) -> Self
```

Sets the expected response type.

```js
loader.setResponseType( 'arraybuffer' );
```

```swift
loader.setResponseType("arraybuffer")
```

### setMimeType

```swift title="Declaration"
public func setMimeType(_ value: String) -> Self
```

Sets the expected MIME type of the loaded file.

```js
loader.setMimeType( 'text/plain; charset=utf-8' );
```

```swift
loader.setMimeType("text/plain; charset=utf-8")
```

### abort

```swift title="Declaration"
open override func abort() -> Self
```

Aborts ongoing requests.

```js
loader.abort();
```

```swift
loader.abort()
```

Defined in `Sources/ThreeLoaders/Data/FileLoader.swift` and module `ThreeLoaders`.

