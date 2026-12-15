import Foundation

/// A global caching system used by loaders.
///
/// ```js
/// THREE.Cache.enabled = true;
/// THREE.Cache.add( 'key', file );
/// const file = THREE.Cache.get( 'key' );
/// ```
///
/// ```swift
/// Cache.enabled = true
/// Cache.add("key", file)
/// let file = Cache.get("key")
/// ```
@MainActor
public enum Cache {
    /// Whether caching is enabled.
    public static var enabled: Bool = false

    /// The dictionary holding cached files.
    public static var files: [String: Any] = [:]

    private static func isBlobURL(_ key: String) -> Bool {
        guard let colon = key.firstIndex(of: ":") else { return false }
        let urlString = String(key[key.index(after: colon)...])
        guard let url = URL(string: urlString), let scheme = url.scheme else { return false }
        return scheme.lowercased() == "blob"
    }

    /// Adds a cache entry. Ignored when caching is disabled.
    public static func add(_ key: String, _ file: Any) {
        if !enabled { return }
        if isBlobURL(key) { return }
        files[key] = file
    }

    /// Returns the cached value for the given key, or `nil`.
    public static func get(_ key: String) -> Any? {
        if !enabled { return nil }
        if isBlobURL(key) { return nil }
        return files[key]
    }

    /// Removes the cached value associated with the given key.
    public static func remove(_ key: String) {
        files.removeValue(forKey: key)
    }

    /// Removes all cached values.
    public static func clear() {
        files = [:]
    }
}
