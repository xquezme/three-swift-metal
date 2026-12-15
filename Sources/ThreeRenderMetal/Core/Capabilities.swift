import Foundation

/// Native platform capability checks corresponding to the browser WebGL utility.
///
/// ThreeSwift renders with Metal; WebGL is not available in the native runtime.
///
/// ```js
/// if ( WebGL.isWebGL2Available() === false ) {
///     document.body.appendChild( WebGL.getWebGL2ErrorMessage() );
/// }
/// ```
///
/// ```swift
/// let available = WebGL.isWebGL2Available()
/// let message = WebGL.getWebGL2ErrorMessage()
/// ```
public enum WebGL: Sendable {
    /// Returns `false` because ThreeSwift uses Metal instead of WebGL.
    public static func isWebGL2Available() -> Bool { false }

    /// Returns whether the given browser drawing buffer color space is available.
    public static func isColorSpaceAvailable(_ colorSpace: String) -> Bool {
        colorSpace == "srgb" || colorSpace == "display-p3"
    }

    /// Returns a message explaining that WebGL 2 is not available on Apple platforms.
    public static func getWebGL2ErrorMessage() -> String {
        "WebGL 2 is not available in the native ThreeSwift runtime. Use MetalRenderer."
    }
}

/// Native platform capability checks corresponding to the browser WebGPU utility.
///
/// ```js
/// if ( WebGPU.isAvailable() === false ) {
///     document.body.appendChild( WebGPU.getErrorMessage() );
/// }
/// ```
///
/// ```swift
/// let available = WebGPU.isAvailable()
/// ```
public enum WebGPU: Sendable {
    /// Returns `false` because ThreeSwift renders through Metal.
    public static func isAvailable() -> Bool { false }

    /// Returns a message explaining that WebGPU is not available on Apple platforms.
    public static func getErrorMessage() -> String {
        "WebGPU is not available in the native ThreeSwift runtime. Use MetalRenderer."
    }
}
