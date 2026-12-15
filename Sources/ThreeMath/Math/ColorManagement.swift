import CoreGraphics
import Foundation
import Synchronization

/// Color-space configuration and conversion helpers.
///
/// ```js
/// THREE.ColorManagement.enabled = true;
/// THREE.ColorManagement.workingToColorSpace( color, THREE.SRGBColorSpace );
/// ```
///
/// ```swift
/// ColorManagement.enabled = true
/// ColorManagement.workingToColorSpace(&color, SRGBColorSpace)
/// ```
public enum ColorManagement: Sendable {
    private struct State: Sendable {
        var enabled = true
        var workingColorSpace: ColorSpace = .srgbLinear
        var spaces: [ColorSpace: ColorSpaceDefinition] = ColorManagement.defaultSpaces()
    }

    private static let state = Mutex(State())

    /// Whether color management is active.
    public static var enabled: Bool {
        get { state.withLock { $0.enabled } }
        set { state.withLock { $0.enabled = newValue } }
    }

    /// The working color space used for color calculations.
    public static var workingColorSpace: ColorSpace {
        get { state.withLock { $0.workingColorSpace } }
        set { state.withLock { $0.workingColorSpace = newValue } }
    }

    /// The registered color space definitions.
    public static var spaces: [ColorSpace: ColorSpaceDefinition] {
        get { state.withLock { $0.spaces } }
        set { state.withLock { $0.spaces = newValue } }
    }

    /// Converts a color from one color space to another.
    @discardableResult
    public static func convert(
        _ color: inout Color,
        _ sourceColorSpace: ColorSpace,
        _ targetColorSpace: ColorSpace,
    ) -> Color {
        let (enabled, spaces) = state.withLock { ($0.enabled, $0.spaces) }

        if !enabled || sourceColorSpace == targetColorSpace || sourceColorSpace == .noColorSpace
            || targetColorSpace == .noColorSpace
        {
            return color
        }

        guard let source = spaces[sourceColorSpace], let target = spaces[targetColorSpace] else {
            return color
        }

        if source.transfer == SRGBTransfer {
            color.r = SRGBToLinear(color.r)
            color.g = SRGBToLinear(color.g)
            color.b = SRGBToLinear(color.b)
        }

        if source.primaries != target.primaries {
            color.applyMatrix3(source.toXYZ)
            color.applyMatrix3(target.fromXYZ)
        }

        if target.transfer == SRGBTransfer {
            color.r = LinearToSRGB(color.r)
            color.g = LinearToSRGB(color.g)
            color.b = LinearToSRGB(color.b)
        }

        return color
    }

    /// Converts a color from the working color space to the target color space.
    @discardableResult
    public static func workingToColorSpace(_ color: inout Color, _ targetColorSpace: ColorSpace) -> Color {
        convert(&color, workingColorSpace, targetColorSpace)
    }

    /// Converts a color from the source color space into the working color space.
    @discardableResult
    public static func colorSpaceToWorking(_ color: inout Color, _ sourceColorSpace: ColorSpace) -> Color {
        convert(&color, sourceColorSpace, workingColorSpace)
    }

    public static func getPrimaries(_ colorSpace: ColorSpace) -> [CGFloat] {
        spaces[colorSpace]?.primaries ?? []
    }

    public static func getTransfer(_ colorSpace: ColorSpace) -> ColorTransfer {
        if colorSpace == .noColorSpace { return LinearTransfer }
        return spaces[colorSpace]?.transfer ?? LinearTransfer
    }

    public static func getToneMappingMode(_ colorSpace: ColorSpace) -> String {
        guard let mode = spaces[colorSpace]?.outputColorSpaceConfig?.toneMappingMode, !mode.isEmpty else {
            return "standard"
        }
        return mode
    }

    @discardableResult
    public static func getLuminanceCoefficients(
        _ target: inout Vector3,
        _ colorSpace: ColorSpace = ColorManagement.workingColorSpace,
    ) -> Vector3 {
        let coefficients = spaces[colorSpace]?.luminanceCoefficients ?? []
        return target.fromArray(coefficients)
    }

    public static func define(_ colorSpaces: [ColorSpace: ColorSpaceDefinition]) {
        state.withLock { state in
            state.spaces.merge(colorSpaces) { _, new in new }
        }
    }

    @discardableResult
    public static func _getMatrix(
        _ targetMatrix: inout Matrix3,
        _ sourceColorSpace: ColorSpace,
        _ targetColorSpace: ColorSpace,
    ) -> Matrix3 {
        let currentSpaces = spaces
        guard let source = currentSpaces[sourceColorSpace], let target = currentSpaces[targetColorSpace] else {
            return targetMatrix
        }
        targetMatrix.copy(target.fromXYZ)
        return targetMatrix.multiply(source.toXYZ)
    }

    public static func _getDrawingBufferColorSpace(_ colorSpace: ColorSpace) -> ColorSpace {
        spaces[colorSpace]?.outputColorSpaceConfig?.drawingBufferColorSpace ?? colorSpace
    }

    public static func _getUnpackColorSpace(_ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> ColorSpace
    {
        spaces[colorSpace]?.workingColorSpaceConfig?.unpackColorSpace ?? colorSpace
    }

    private static func defaultSpaces() -> [ColorSpace: ColorSpaceDefinition] {
        let rec709Primaries: [CGFloat] = [0.640, 0.330, 0.300, 0.600, 0.150, 0.060]
        let rec709LuminanceCoefficients: [CGFloat] = [0.2126, 0.7152, 0.0722]
        let d65: [CGFloat] = [0.3127, 0.3290]

        var linearRec709ToXYZ = Matrix3()
        linearRec709ToXYZ.set(
            0.4123908,
            0.3575843,
            0.1804808,
            0.2126390,
            0.7151687,
            0.0721923,
            0.0193308,
            0.1191948,
            0.9505322,
        )
        var xyzToLinearRec709 = Matrix3()
        xyzToLinearRec709.set(
            3.2409699,
            -1.5373832,
            -0.4986108,
            -0.9692436,
            1.8759675,
            0.0415551,
            0.0556301,
            -0.2039770,
            1.0569715,
        )

        return [
            .srgbLinear: ColorSpaceDefinition(
                primaries: rec709Primaries,
                whitePoint: d65,
                transfer: LinearTransfer,
                toXYZ: linearRec709ToXYZ,
                fromXYZ: xyzToLinearRec709,
                luminanceCoefficients: rec709LuminanceCoefficients,
                workingColorSpaceConfig: .init(unpackColorSpace: SRGBColorSpace),
                outputColorSpaceConfig: .init(drawingBufferColorSpace: SRGBColorSpace),
            ),
            .srgb: ColorSpaceDefinition(
                primaries: rec709Primaries,
                whitePoint: d65,
                transfer: SRGBTransfer,
                toXYZ: linearRec709ToXYZ,
                fromXYZ: xyzToLinearRec709,
                luminanceCoefficients: rec709LuminanceCoefficients,
                outputColorSpaceConfig: .init(drawingBufferColorSpace: SRGBColorSpace),
            ),
        ]
    }
}

/// Converts an sRGB channel value to linear sRGB.
public func SRGBToLinear(_ c: CGFloat) -> CGFloat {
    c < 0.04045 ? c * 0.0773993808 : pow(c * 0.9478672986 + 0.0521327014, 2.4)
}

/// Converts a linear sRGB channel value to sRGB.
public func LinearToSRGB(_ c: CGFloat) -> CGFloat {
    c < 0.0031308 ? c * 12.92 : 1.055 * pow(c, 0.41666) - 0.055
}
