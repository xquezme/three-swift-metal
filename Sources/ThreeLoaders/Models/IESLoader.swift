import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Loads photometric IES light profile data as a `DataTexture`.
///
/// ```js
/// const loader = new IESLoader();
/// const texture = await loader.loadAsync( 'lights/ies.txt' );
/// ```
///
/// ```swift
/// let loader = IESLoader()
/// let texture = try await loader.loadAsync("lights/ies.txt") as? DataTexture
/// ```
@MainActor
open class IESLoader: Loader {
    /// The texture data type. Defaults to `HalfFloatType`.
    public var type: TextureDataType = HalfFloatType

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an IES file from the given URL.
    public func load(
        _ url: String,
        _ onLoad: ((DataTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("text")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                let text: String?
                if let value = payload as? String {
                    text = value
                } else if let data = payload as? Data {
                    text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
                } else {
                    text = nil
                }
                guard let text else {
                    let error = LoaderError("IESLoader: Expected text data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(text))
            },
            onProgress,
            onError,
        )
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onTexture: ((DataTexture) -> Void)? = onLoad.map { handler in { texture in handler(texture) } }
        load(url, onTexture, onProgress, onError)
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: DataTexture?
        var thrown: Error?
        var finished = false
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("text")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            fileLoader.load(
                url,
                { payload in
                    let text: String?
                    if let value = payload as? String {
                        text = value
                    } else if let data = payload as? Data {
                        text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
                    } else {
                        text = nil
                    }
                    if let text {
                        result = self.parse(text)
                    } else {
                        thrown = LoaderError("IESLoader: Expected text data for \"\(url)\".")
                    }
                    finished = true
                    continuation.resume()
                },
                onProgress,
                { error in
                    thrown = error
                    finished = true
                    continuation.resume()
                },
            )
        }
        if let thrown { throw thrown }
        guard finished, let result else {
            throw LoaderError("IESLoader: No texture was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses IES text into a `DataTexture`.
    public func parse(_ text: String) -> DataTexture {
        let lamp = IESLamp(text)
        let values = iesValues(lamp, type: type)
        let texture = DataTexture(
            typedArray(values, type: type),
            180,
            values.count / 180,
            RedFormat,
            type,
        )
        texture.minFilter = LinearFilter
        texture.magFilter = LinearFilter
        texture.wrapT = RepeatWrapping
        texture.needsUpdate = true
        return texture
    }

    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return parse(text)
        }
        if let data = data as? Data {
            return parse(LoaderUtils.decodeText(data, "text/plain; charset=utf-8"))
        }
        return nil
    }

    private func typedArray(_ values: [CGFloat], type: TextureDataType) -> TypedArray {
        switch type {
        case .unsignedByte:
            return .uint8(values.map { UInt8(max(0, min(255, Int($0 * 255)))) })
        case .halfFloat:
            return .uint16(values.map { DataUtils.toHalfFloat($0) })
        default:
            return TypedArray(values, kind: .float32)
        }
    }

    private func iesValues(_ lamp: IESLamp, type: TextureDataType) -> [CGFloat] {
        let width = lamp.numHorAngles == 1 ? 1 : 360
        let height = 180
        let size = width * height
        var data = [CGFloat](repeating: 0, count: size)

        func interpolateCandelaValues(_ phi: CGFloat, _ theta: CGFloat) -> CGFloat {
            var phiIndex = 0
            var thetaIndex = 0
            var startTheta: CGFloat = 0
            var endTheta: CGFloat = 0
            var startPhi: CGFloat = 0
            var endPhi: CGFloat = 0
            if lamp.numHorAngles > 1 {
                for i in 0..<(lamp.numHorAngles - 1) where theta < lamp.horAngles[i + 1] || i == lamp.numHorAngles - 2 {
                    thetaIndex = i
                    startTheta = lamp.horAngles[i]
                    endTheta = lamp.horAngles[i + 1]
                    break
                }
            }
            if lamp.numVerAngles > 1 {
                for i in 0..<(lamp.numVerAngles - 1) where phi < lamp.verAngles[i + 1] || i == lamp.numVerAngles - 2 {
                    phiIndex = i
                    startPhi = lamp.verAngles[i]
                    endPhi = lamp.verAngles[i + 1]
                    break
                }
            }
            let deltaTheta = endTheta - startTheta
            let deltaPhi = endPhi - startPhi
            if deltaPhi == 0 { return 0 }
            let t1 = deltaTheta == 0 ? 0 : (theta - startTheta) / deltaTheta
            let t2 = (phi - startPhi) / deltaPhi
            let nextThetaIndex = deltaTheta == 0 ? thetaIndex : thetaIndex + 1
            let v1 = MathUtils.lerp(
                lamp.candelaValues[thetaIndex][phiIndex],
                lamp.candelaValues[nextThetaIndex][phiIndex],
                t1,
            )
            let v2 = MathUtils.lerp(
                lamp.candelaValues[thetaIndex][phiIndex + 1],
                lamp.candelaValues[nextThetaIndex][phiIndex + 1],
                t1,
            )
            return MathUtils.lerp(v1, v2, t2)
        }

        let endTheta = lamp.horAngles[lamp.numHorAngles - 1]
        for i in 0..<size {
            let theta = i % width
            let phi = i / width
            var sampleTheta = CGFloat(theta)
            if endTheta != 0 && sampleTheta > endTheta {
                sampleTheta = sampleTheta.truncatingRemainder(dividingBy: endTheta * 2)
                if sampleTheta > endTheta {
                    sampleTheta = endTheta * 2 - sampleTheta
                }
            }
            let samplePhi = CGFloat(phi) * 180 / CGFloat(height - 1)
            data[phi + theta * height] = interpolateCandelaValues(samplePhi, sampleTheta)
        }

        switch type {
        case .unsignedByte:
            return data
        case .halfFloat:
            return data
        case .float:
            return data
        default:
            ThreeCore.error("IESLoader: Unsupported type: \(type)")
            return data
        }
    }
}

private final class IESLamp {
    var verAngles: [CGFloat] = []
    var horAngles: [CGFloat] = []
    var candelaValues: [[CGFloat]] = []
    var numVerAngles = 0
    var numHorAngles = 0
    var multiplier: CGFloat = 1
    var ballFactor: CGFloat = 1
    var blpFactor: CGFloat = 1
    private var lines: [String] = []
    private var lineNumber = 0

    init(_ text: String) {
        lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        while lineNumber < lines.count {
            let line = lines[lineNumber]
            lineNumber += 1
            if line.contains("TILT") {
                if line.contains("INCLUDE") {
                    readTilt()
                }
                break
            }
        }
        readLampValues()
        readLampFactors()
        for _ in 0..<numHorAngles {
            candelaValues.append([])
        }
        readArray(numVerAngles, &verAngles)
        readArray(numHorAngles, &horAngles)
        for i in 0..<numHorAngles {
            readArray(numVerAngles, &candelaValues[i])
        }
        for i in 0..<numHorAngles {
            for j in 0..<numVerAngles {
                candelaValues[i][j] *= multiplier * ballFactor * blpFactor
            }
        }
        let baseAngle = horAngles.first ?? 0
        var maxValue: CGFloat = -1
        for i in 0..<numHorAngles {
            horAngles[i] -= baseAngle
            for j in 0..<numVerAngles {
                maxValue = max(maxValue, candelaValues[i][j])
            }
        }
        let endAngle = horAngles[numHorAngles - 1]
        if endAngle > 180 && endAngle < 360 {
            horAngles.append(360)
            candelaValues.append(candelaValues[0])
            numHorAngles = horAngles.count
        }
        if maxValue > 0 {
            for i in 0..<numHorAngles {
                for j in 0..<numVerAngles {
                    candelaValues[i][j] /= maxValue
                }
            }
        }
    }

    private func textToArray(_ text: String) -> [String] {
        let normalized =
            text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: " ")
        return normalized.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)
    }

    private func readArray(_ count: Int, _ array: inout [CGFloat]) {
        while array.count < count && lineNumber < lines.count {
            let line = lines[lineNumber]
            lineNumber += 1
            for token in textToArray(line) {
                if let value = Double(token).map({ CGFloat($0) }) {
                    array.append(value)
                }
            }
        }
    }

    private func readLineValues() -> [String] {
        guard lineNumber < lines.count else { return [] }
        let line = lines[lineNumber]
        lineNumber += 1
        return textToArray(line)
    }

    private func readTilt() {
        _ = readLineValues()
        let count = Int(Double(readLineValues().first ?? "0").map { CGFloat($0) } ?? 0)
        var angles: [CGFloat] = []
        var factors: [CGFloat] = []
        readArray(count, &angles)
        readArray(count, &factors)
    }

    private func readLampValues() {
        var values: [CGFloat] = []
        readArray(10, &values)
        guard values.count >= 10 else { return }
        multiplier = values[2]
        numVerAngles = Int(values[3])
        numHorAngles = Int(values[4])
    }

    private func readLampFactors() {
        var values: [CGFloat] = []
        readArray(3, &values)
        guard values.count >= 3 else { return }
        ballFactor = values[0]
        blpFactor = values[1]
    }
}
