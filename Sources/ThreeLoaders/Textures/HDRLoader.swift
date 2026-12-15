import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

private struct HDRHeaderInfo {
    var valid: Int = 0
    var string: String = ""
    var comments: String = ""
    var programtype: String = "RGBE"
    var format: String = ""
    var gamma: CGFloat = 1.0
    var exposure: CGFloat = 1.0
    var width: Int = 0
    var height: Int = 0
}

/// Loads Radiance RGBE `.hdr` textures.
///
/// The decoder parses the Radiance header, expands RLE or flat scanlines, and
/// converts RGBE bytes to linear half-float (`HalfFloatType`, the default) or
/// full float (`FloatType`) RGBA data. The resulting `DataTexture` uses
/// linear-sRGB color space, linear filtering, and `flipY = true` to match
/// Three.js.
///
/// ```js
/// const loader = new HDRLoader();
/// const envMap = await loader.loadAsync( 'textures/equirectangular/blouberg_sunrise_2_1k.hdr' );
/// envMap.mapping = THREE.EquirectangularReflectionMapping;
///
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let loader = HDRLoader()
/// let envMap = try await loader.loadAsync("textures/equirectangular/blouberg_sunrise_2_1k.hdr") as? DataTexture
/// envMap?.mapping = EquirectangularReflectionMapping
///
/// scene.environment = envMap
/// ```
@MainActor
open class HDRLoader: DataTextureLoader {
    /// The requested texture data type: `HalfFloatType` by default, or `FloatType`.
    public var type: TextureDataType = HalfFloatType

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the texture data type used by `parse(_:)`.
    ///
    /// ```js
    /// loader.setDataType( THREE.FloatType );
    /// ```
    ///
    /// ```swift
    /// loader.setDataType(FloatType)
    /// ```
    @discardableResult
    public func setDataType(_ value: TextureDataType) -> Self {
        type = value
        return self
    }

    /// Parses Radiance RGBE texture bytes and returns texture data.
    ///
    /// ```js
    /// const texData = loader.parse( arrayBuffer );
    /// ```
    ///
    /// ```swift
    /// let texData = try loader.parse(data)
    /// ```
    public override func parse(_ buffer: Data) throws -> TexData {
        let bytes = [UInt8](buffer)
        var position = 0
        let header = try HDRLoader.readHeader(bytes, position: &position)
        let pixels = try HDRLoader.readPixelsRLE(
            Array(bytes[position...]),
            width: header.width,
            height: header.height,
        )

        let numElements = pixels.count / 4
        let data: TypedArray
        let resolvedType: TextureDataType

        switch type {
        case FloatType:
            var floats = [CGFloat](repeating: 0, count: numElements * 4)
            for index in 0..<numElements {
                let exponent = Int(pixels[index * 4 + 3])
                let scale = CGFloat(pow(2.0, Double(exponent) - 128.0)) / 255.0
                floats[index * 4] = CGFloat(pixels[index * 4]) * scale
                floats[index * 4 + 1] = CGFloat(pixels[index * 4 + 1]) * scale
                floats[index * 4 + 2] = CGFloat(pixels[index * 4 + 2]) * scale
                floats[index * 4 + 3] = 1
            }
            data = TypedArray(floats, kind: .float32)
            resolvedType = FloatType
        case HalfFloatType:
            var halves = [UInt16](repeating: 0, count: numElements * 4)
            for index in 0..<numElements {
                let exponent = Int(pixels[index * 4 + 3])
                let scale = CGFloat(pow(2.0, Double(exponent) - 128.0)) / 255.0
                for component in 0..<3 {
                    let value = CGFloat(pixels[index * 4 + component]) * scale
                    halves[index * 4 + component] = DataUtils.toHalfFloat(min(value, 65504))
                }
                halves[index * 4 + 3] = DataUtils.toHalfFloat(1)
            }
            data = TypedArray.uint16(halves)
            resolvedType = HalfFloatType
        default:
            throw LoaderError("HDRLoader: Unsupported type: \(type.rawValue)")
        }

        return TexData(
            width: header.width,
            height: header.height,
            data: data,
            type: resolvedType,
            flipY: true,
            generateMipmaps: false,
            colorSpace: LinearSRGBColorSpace,
            magFilter: LinearFilter,
            minFilter: LinearFilter,
            header: header.string,
            gamma: header.gamma,
            exposure: header.exposure,
        )
    }

    private static func readHeader(
        _ bytes: [UInt8],
        position: inout Int,
    ) throws -> HDRHeaderInfo {
        var info = HDRHeaderInfo()

        func readLine() -> String? {
            guard position < bytes.count else { return nil }
            var end = position
            while end < bytes.count {
                if bytes[end] == 0x0A {
                    let line = String(decoding: bytes[position..<end], as: UTF8.self)
                    position = end + 1
                    return line
                }
                end += 1
            }
            return nil
        }

        guard let firstLine = readLine() else {
            throw LoaderError("HDRLoader: Read Error: no header found")
        }
        guard let programType = capture("^#?(\\S+)", in: firstLine) else {
            throw LoaderError("HDRLoader: Bad File Format: bad initial token")
        }
        info.valid |= 1
        info.programtype = programType
        info.string += firstLine + "\n"

        while true {
            guard let line = readLine() else { break }
            info.string += line + "\n"

            if line.hasPrefix("#") {
                info.comments += line + "\n"
                continue
            }
            if let value = capture("^\\s*GAMMA\\s*=\\s*(\\d+(\\.\\d+)?)\\s*$", in: line) {
                info.gamma = CGFloat(value) ?? info.gamma
            }
            if let value = capture("^\\s*EXPOSURE\\s*=\\s*(\\d+(\\.\\d+)?)\\s*$", in: line) {
                info.exposure = CGFloat(value) ?? info.exposure
            }
            if let value = capture("^\\s*FORMAT=(\\S+)\\s*$", in: line) {
                info.valid |= 2
                info.format = value
            }
            if let dims = captures("^\\s*-Y\\s+(\\d+)\\s+\\+X\\s+(\\d+)\\s*$", in: line), dims.count == 2,
                let height = Int(dims[0]), let width = Int(dims[1])
            {
                info.valid |= 4
                info.height = height
                info.width = width
            }
            if info.valid & 2 != 0, info.valid & 4 != 0 {
                break
            }
        }

        if info.valid & 2 == 0 {
            throw LoaderError("HDRLoader: Bad File Format: missing format specifier")
        }
        if info.valid & 4 == 0 {
            throw LoaderError("HDRLoader: Bad File Format: missing image size specifier")
        }
        return info
    }

    private static func readPixelsRLE(
        _ buffer: [UInt8],
        width: Int,
        height: Int,
    ) throws -> [UInt8] {
        let scanlineWidth = width
        let b0 = buffer.count > 0 ? buffer[0] : 0
        let b1 = buffer.count > 1 ? buffer[1] : 0
        let b2 = buffer.count > 2 ? buffer[2] : 0
        let flat =
            scanlineWidth < 8
            || scanlineWidth > 0x7fff
            || b0 != 2
            || b1 != 2
            || (b2 & 0x80) != 0
        if flat {
            return buffer
        }

        guard buffer.count >= 4, ((Int(buffer[2]) << 8) | Int(buffer[3])) == scanlineWidth else {
            throw LoaderError("HDRLoader: Bad File Format: wrong scanline width")
        }

        var data = [UInt8](repeating: 0, count: 4 * width * height)
        let ptrEnd = 4 * scanlineWidth
        var scanline = [UInt8](repeating: 0, count: ptrEnd)
        var offset = 0
        var position = 0
        var scanlinesRemaining = height

        while scanlinesRemaining > 0 && position < buffer.count {
            guard position + 4 <= buffer.count else {
                throw LoaderError("HDRLoader: Read Error: truncated scanline header")
            }
            let start0 = buffer[position]
            let start1 = buffer[position + 1]
            let start2 = buffer[position + 2]
            let start3 = buffer[position + 3]
            position += 4
            guard start0 == 2, start1 == 2, ((Int(start2) << 8) | Int(start3)) == scanlineWidth else {
                throw LoaderError("HDRLoader: Bad File Format: bad rgbe scanline format")
            }

            var ptr = 0
            while ptr < ptrEnd && position < buffer.count {
                var count = Int(buffer[position])
                position += 1
                let isEncodedRun = count > 128
                if isEncodedRun {
                    count -= 128
                }
                if count == 0 || ptr + count > ptrEnd {
                    throw LoaderError("HDRLoader: Bad File Format: bad scanline data")
                }
                if isEncodedRun {
                    guard position < buffer.count else {
                        throw LoaderError("HDRLoader: Read Error: truncated scanline data")
                    }
                    let byteValue = buffer[position]
                    position += 1
                    for index in 0..<count {
                        scanline[ptr + index] = byteValue
                    }
                    ptr += count
                } else {
                    guard position + count <= buffer.count else {
                        throw LoaderError("HDRLoader: Read Error: truncated scanline data")
                    }
                    for index in 0..<count {
                        scanline[ptr + index] = buffer[position + index]
                    }
                    ptr += count
                    position += count
                }
            }
            guard ptr == ptrEnd else {
                throw LoaderError("HDRLoader: Read Error: truncated scanline data")
            }

            for index in 0..<scanlineWidth {
                data[offset] = scanline[index]
                data[offset + 1] = scanline[index + scanlineWidth]
                data[offset + 2] = scanline[index + scanlineWidth * 2]
                data[offset + 3] = scanline[index + scanlineWidth * 3]
                offset += 4
            }
            scanlinesRemaining -= 1
        }

        return data
    }

    private static func capture(_ pattern: String, in text: String) -> String? {
        captures(pattern, in: text)?.first
    }

    private static func captures(_ pattern: String, in text: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard let match = regex.firstMatch(in: text, range: range) else { return nil }
        var values: [String] = []
        for index in 1..<match.numberOfRanges {
            if let swiftRange = Range(match.range(at: index), in: text) {
                values.append(String(text[swiftRange]))
            } else {
                values.append("")
            }
        }
        return values
    }
}

/// Deprecated alias for `HDRLoader`.
///
/// Three.js keeps `RGBELoader` as a thin subclass of `HDRLoader` with the
/// same parsing and loading behavior.
///
/// ```js
/// const loader = new RGBELoader();
/// const texture = await loader.loadAsync( 'texture.hdr' );
/// ```
///
/// ```swift
/// let loader = RGBELoader()
/// let texture = try await loader.loadAsync("texture.hdr") as? DataTexture
/// ```
@MainActor
open class RGBELoader: HDRLoader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }
}
