/// The intended usage pattern of a GPU data store.
///
/// ```js
/// attribute.setUsage( THREE.DynamicDrawUsage );
/// ```
///
/// ```swift
/// attribute.setUsage(DynamicDrawUsage)
/// ```
public enum Usage: Int, Sendable, Hashable {
    case staticDraw = 35044
    case dynamicDraw = 35048
    case streamDraw = 35040
    case staticRead = 35045
    case dynamicRead = 35049
    case streamRead = 35041
    case staticCopy = 35046
    case dynamicCopy = 35050
    case streamCopy = 35042
}

/// The data is set once and used many times.
public let StaticDrawUsage: Usage = .staticDraw

/// The data is set often and used many times.
public let DynamicDrawUsage: Usage = .dynamicDraw

/// The data is set once and used a few times.
public let StreamDrawUsage: Usage = .streamDraw

/// The data is set once and read many times.
public let StaticReadUsage: Usage = .staticRead

/// The data is set often and read many times.
public let DynamicReadUsage: Usage = .dynamicRead

/// The data is set once and read a few times.
public let StreamReadUsage: Usage = .streamRead

/// The data is set once and copied many times.
public let StaticCopyUsage: Usage = .staticCopy

/// The data is set often and copied many times.
public let DynamicCopyUsage: Usage = .dynamicCopy

/// The data is set once and copied a few times.
public let StreamCopyUsage: Usage = .streamCopy
