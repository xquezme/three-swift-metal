import Metal

/// Convenience entry points for capturing simple offscreen Metal frames as bitmaps.
@MainActor
public enum MetalSnapshotCapture {
    /// Renders an offscreen pass filled with a clear color and returns its RGBA8 bitmap.
    ///
    /// Uses `MTLCreateSystemDefaultDevice()` when `device` is nil. Channel values are normalized
    /// 0...1 values passed through to the render pass clear color.
    public static func captureClearColor(
        red: Double,
        green: Double,
        blue: Double,
        alpha: Double = 1.0,
        width: Int,
        height: Int,
        device: MTLDevice? = nil,
    ) throws -> SnapshotBitmap {
        let target = try MetalOffscreenTarget(width: width, height: height, device: device)
        try target.renderClearPass(
            clearColor: MetalClearColor(red: red, green: green, blue: blue, alpha: alpha)
        )
        return try target.readPixels()
    }
}
