import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries

/// Renders a geometry UV layout into a debug image.
///
/// ```js
/// const canvas = UVsDebug( new THREE.SphereGeometry(), 512 );
/// ```
///
/// ```swift
/// let image = UVsDebug.createImage(for: SphereGeometry(), size: 512)
/// ```
@MainActor
public enum UVsDebug {
    /// Draws UV triangles and returns a white-background debug image.
    public static func createImage(for geometry: BufferGeometry, size: Int = 1024) -> CGImage? {
        let width = max(1, size)
        let height = max(1, size)
        guard let uv = geometry.getAttribute("uv") as? BufferAttribute,
            let position = geometry.getAttribute("position") as? BufferAttribute
        else {
            return nil
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            return nil
        }
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setStrokeColor(CGColor(red: 63.0 / 255, green: 63.0 / 255, blue: 63.0 / 255, alpha: 1))
        context.setLineWidth(1)
        let index = geometry.getIndex()
        let triangleCount = index != nil ? index!.count / 3 : position.count / 3
        func point(_ vertex: Int) -> CGPoint {
            let u = CGFloat(uv.getX(vertex))
            let v = CGFloat(uv.getY(vertex))
            return CGPoint(x: u * CGFloat(width), y: v * CGFloat(height))
        }
        for triangle in 0..<triangleCount {
            let base = triangle * 3
            let a: Int
            let b: Int
            let c: Int
            if let index {
                a = Int(index.getX(base))
                b = Int(index.getX(base + 1))
                c = Int(index.getX(base + 2))
            } else {
                a = base
                b = base + 1
                c = base + 2
            }
            let p0 = point(a)
            let p1 = point(b)
            let p2 = point(c)
            context.move(to: p0)
            context.addLine(to: p1)
            context.addLine(to: p2)
            context.closePath()
            context.strokePath()
        }
        return context.makeImage()
    }
}
