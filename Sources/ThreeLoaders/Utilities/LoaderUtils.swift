import Foundation

/// Utility functions shared by asset loaders.
///
/// ```js
/// const base = THREE.LoaderUtils.extractUrlBase( 'models/gltf/scene.glb' );
/// const path = THREE.LoaderUtils.resolveURL( 'textures/skin.png', base );
/// ```
///
/// ```swift
/// let base = LoaderUtils.extractUrlBase("models/gltf/scene.glb")
/// let path = LoaderUtils.resolveURL("textures/skin.png", base)
/// ```
public enum LoaderUtils: Sendable {
    /// Extracts the base URL from the given URL.
    ///
    /// ```js
    /// const base = THREE.LoaderUtils.extractUrlBase( '/path/to/model.glb' );
    /// ```
    ///
    /// ```swift
    /// let base = LoaderUtils.extractUrlBase("/path/to/model.glb")
    /// ```
    public static func extractUrlBase(_ url: String) -> String {
        guard let index = url.lastIndex(of: "/") else {
            return "./"
        }
        return String(url[...index])
    }

    /// Resolves a relative URL against the given base path.
    ///
    /// Absolute URLs, protocol-relative URLs, data URIs, and blob URLs are returned
    /// unchanged. Invalid or empty URLs return an empty string.
    ///
    /// ```js
    /// const resolved = THREE.LoaderUtils.resolveURL( '/img.png', 'https://example.com/assets/scene.json' );
    /// ```
    ///
    /// ```swift
    /// let resolved = LoaderUtils.resolveURL("/img.png", "https://example.com/assets/scene.json")
    /// ```
    public static func resolveURL(_ url: String, _ path: String) -> String {
        guard !url.isEmpty else { return "" }

        var basePath = path
        if basePath.range(of: #"^https?://"#, options: [.regularExpression, .caseInsensitive]) != nil,
            url.hasPrefix("/")
        {
            if let hostEnd = basePath.range(
                of: #"(?<=^https?://)[^/]+"#,
                options: [.regularExpression, .caseInsensitive],
            ) {
                basePath = String(basePath[..<hostEnd.upperBound])
            }
        }

        if url.range(of: #"^(https?:)?//"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return url
        }
        if url.range(of: #"^data:.*,.*$"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return url
        }
        if url.range(of: #"^blob:.*$"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return url
        }
        return basePath + url
    }

    /// Decodes text from binary data using the charset declared in the MIME type.
    ///
    /// Browser `TextDecoder` label lookup is replaced with Foundation string
    /// encodings. UTF-8 is used when no charset is declared or the label is unknown.
    ///
    /// ```js
    /// const text = new TextDecoder( 'utf-8' ).decode( bytes );
    /// ```
    ///
    /// ```swift
    /// let text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
    /// ```
    public static func decodeText(_ data: Data, _ mimeType: String = "") -> String {
        if let encoding = textEncoding(from: mimeType),
            let text = String(data: data, encoding: encoding)
        {
            return text
        }
        return String(decoding: data, as: UTF8.self)
    }

    private static func textEncoding(from mimeType: String) -> String.Encoding? {
        let pattern = #"charset\s*=\s*"?([^;"\s]*)"?"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return .utf8
        }
        let range = NSRange(location: 0, length: (mimeType as NSString).length)
        guard let match = regex.firstMatch(in: mimeType, options: [], range: range),
            match.numberOfRanges > 1,
            let labelRange = Range(match.range(at: 1), in: mimeType)
        else {
            return .utf8
        }
        let label = mimeType[labelRange].lowercased()
        switch label {
        case "utf-8", "utf8", "unicode-1-1-utf-8":
            return .utf8
        case "ascii", "us-ascii":
            return .ascii
        case "iso-8859-1", "latin1", "l1":
            return .isoLatin1
        case "windows-1252", "cp1252":
            return .windowsCP1252
        case "utf-16", "utf-16le":
            return .utf16LittleEndian
        case "utf-16be":
            return .utf16BigEndian
        case "utf-32", "utf-32le":
            return .utf32LittleEndian
        case "utf-32be":
            return .utf32BigEndian
        default:
            return .utf8
        }
    }
}
