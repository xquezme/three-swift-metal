import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

/// Creates a textured text plane for XR scenes.
///
/// ```js
/// const label = createText( 'Hello', 0.2 );
/// ```
///
/// ```swift
/// let label = createText("Hello", height: 0.2)
/// ```
@MainActor
public func createText(_ message: String, height: CGFloat = 0.5) -> Mesh {
    let fontSize: CGFloat = 100
    #if os(macOS)
        let font = NSFont(name: "Arial", size: fontSize) ?? NSFont.systemFont(ofSize: fontSize)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.white,
        ]
        let size = (message as NSString).size(withAttributes: attributes)
        let textWidth = max(1, Int(ceil(size.width)))
        let textHeight = Int(fontSize)
        let image = NSImage(size: NSSize(width: textWidth, height: textHeight))
        image.lockFocus()
        NSColor.clear.set()
        NSRect(x: 0, y: 0, width: textWidth, height: textHeight).fill()
        (message as NSString).draw(
            at: NSPoint(x: 0, y: max(0, (CGFloat(textHeight) - size.height) * 0.5)),
            withAttributes: attributes,
        )
        image.unlockFocus()
        var proposed = NSRect(x: 0, y: 0, width: textWidth, height: textHeight)
        guard let cgImage = image.cgImage(forProposedRect: &proposed, context: nil, hints: nil) else {
            return textMesh(
                message: message,
                textWidth: textWidth,
                textHeight: textHeight,
                height: height,
                rgba: [UInt8](repeating: 0, count: textWidth * textHeight * 4),
            )
        }
    #elseif os(iOS)
        let font = UIFont(name: "Arial", size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.white,
        ]
        let size = (message as NSString).size(withAttributes: attributes)
        let textWidth = max(1, Int(ceil(size.width)))
        let textHeight = Int(fontSize)
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: textWidth, height: textHeight))
        let image = renderer.image { context in
            UIColor.clear.setFill()
            context.fill(CGRect(x: 0, y: 0, width: textWidth, height: textHeight))
            (message as NSString).draw(
                at: CGPoint(x: 0, y: max(0, (CGFloat(textHeight) - size.height) * 0.5)),
                withAttributes: attributes,
            )
        }
        guard let cgImage = image.cgImage else {
            return textMesh(
                message: message,
                textWidth: textWidth,
                textHeight: textHeight,
                height: height,
                rgba: [UInt8](repeating: 0, count: textWidth * textHeight * 4),
            )
        }
    #else
        let textWidth = max(1, message.count * 50)
        let textHeight = Int(fontSize)
        return textMesh(
            message: message,
            textWidth: textWidth,
            textHeight: textHeight,
            height: height,
            rgba: [UInt8](repeating: 0, count: textWidth * textHeight * 4),
        )
    #endif
    #if os(macOS) || os(iOS)
        let width = cgImage.width
        let heightPx = cgImage.height
        var rgba = [UInt8](repeating: 0, count: width * heightPx * 4)
        rgba.withUnsafeMutableBytes { rawBuffer in
            if let context = CGContext(
                data: rawBuffer.baseAddress,
                width: width,
                height: heightPx,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            ) {
                context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: heightPx))
            }
        }
        return textMesh(
            message: message,
            textWidth: textWidth,
            textHeight: textHeight,
            height: height,
            rgba: rgba,
            actualWidth: width,
            actualHeight: heightPx,
        )
    #endif
}

@MainActor
private func textMesh(
    message: String,
    textWidth: Int,
    textHeight: Int,
    height: CGFloat,
    rgba: [UInt8],
    actualWidth: Int? = nil,
    actualHeight: Int? = nil,
) -> Mesh {
    let width = max(1, actualWidth ?? textWidth)
    let pixelHeight = max(1, actualHeight ?? textHeight)
    let values = rgba.map { CGFloat($0) / 255 }
    let texture = DataTexture(
        TypedArray(values, kind: .uint8),
        width,
        pixelHeight,
        RGBAFormat,
        UnsignedByteType,
        UVMapping,
        ClampToEdgeWrapping,
        ClampToEdgeWrapping,
        LinearFilter,
        LinearMipmapLinearFilter,
        1,
        SRGBColorSpace,
    )
    texture.flipY = true
    texture.needsUpdate = true
    let material = MeshBasicMaterial()
    material.color = Color(0xffffff)
    material.side = DoubleSide
    material.map = texture
    material.transparent = true
    let aspect = CGFloat(width) / CGFloat(pixelHeight)
    let geometry = PlaneGeometry(height * aspect, height)
    let mesh = Mesh(geometry, material)
    mesh.name = message
    return mesh
}
