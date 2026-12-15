---
title: "Cache"
sidebar_label: "Cache"
description: "A global caching system used by loaders."
---

```swift title="Declaration"
public enum Cache
```

A global caching system used by loaders.

```js
THREE.Cache.enabled = true;
THREE.Cache.add( 'key', file );
const file = THREE.Cache.get( 'key' );
```

```swift
Cache.enabled = true
Cache.add("key", file)
let file = Cache.get("key")
```

## Properties

### enabled

```swift title="Declaration"
public static var enabled: Bool = false
```

Whether caching is enabled.

### files

```swift title="Declaration"
public static var files: [String: Any] = [:]
```

The dictionary holding cached files.

## Methods

### add

```swift title="Declaration"
public static func add(_ key: String, _ file: Any)
```

Adds a cache entry. Ignored when caching is disabled.

### get

```swift title="Declaration"
public static func get(_ key: String) -> Any?
```

Returns the cached value for the given key, or `nil`.

### remove

```swift title="Declaration"
public static func remove(_ key: String)
```

Removes the cached value associated with the given key.

### clear

```swift title="Declaration"
public static func clear()
```

Removes all cached values.

Defined in `Sources/ThreeCore/Utilities/Cache.swift` and module `ThreeCore`.

