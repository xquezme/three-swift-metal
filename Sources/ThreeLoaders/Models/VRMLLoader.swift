import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Errors thrown by `VRMLLoader`.
public enum VRMLLoaderError: Error, LocalizedError, Sendable, Equatable {
    case invalidHeader
    case invalidData
    case unsupportedFeature(String)

    public var errorDescription: String? {
        switch self {
        case .invalidHeader: return "VRMLLoader: Invalid VRML header."
        case .invalidData: return "VRMLLoader: Invalid VRML data."
        case .unsupportedFeature(let feature): return "VRMLLoader: Unsupported VRML feature \(feature)."
        }
    }
}

/// Loads VRML 2.0 scene geometry into a scene graph group.
///
/// ```js
/// const loader = new VRMLLoader();
/// const scene = loader.parse( text );
/// ```
///
/// ```swift
/// let scene = try VRMLLoader().parse(text)
/// ```
@MainActor
open class VRMLLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads a VRML file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((Group) -> Void)? = nil,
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
                    text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii)
                } else {
                    text = nil
                }
                guard let text else {
                    onError?(VRMLLoaderError.invalidData)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(text))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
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
        let onGroup: ((Group) -> Void)? = onLoad.map { handler in { scene in handler(scene) } }
        load(url, onGroup, onProgress, onError)
    }

    public func parse(_ data: Data) throws -> Group {
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            throw VRMLLoaderError.invalidData
        }
        return try parse(text)
    }

    /// Parses VRML text into a `Group` of mesh shapes.
    public func parse(_ text: String) throws -> Group {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains("#VRML") || trimmed.contains("Shape") else {
            throw VRMLLoaderError.invalidHeader
        }
        let root = Group()
        root.name = "VRML"
        let coordinateBlocks = matches(in: text, pattern: #"point\s*\[(.*?)\]"#)
        let indexBlocks = matches(in: text, pattern: #"coordIndex\s*\[(.*?)\]"#)
        if coordinateBlocks.isEmpty {
            return root
        }
        let shapeCount = max(coordinateBlocks.count, indexBlocks.count)
        for shapeIndex in 0..<shapeCount {
            let coordinateText =
                shapeIndex < coordinateBlocks.count ? coordinateBlocks[shapeIndex] : coordinateBlocks.last ?? ""
            let numbers = coordinateText.split(whereSeparator: {
                $0 == " " || $0 == "\n" || $0 == "\r" || $0 == "\t" || $0 == ","
            }).compactMap { CGFloat($0) }
            guard numbers.count >= 3 else { continue }
            var positions: [CGFloat] = []
            var points: [Vector3] = []
            for i in stride(from: 0, to: numbers.count - 2, by: 3) {
                let point = Vector3(numbers[i], numbers[i + 1], numbers[i + 2])
                points.append(point)
                positions.append(contentsOf: [point.x, point.y, point.z])
            }
            var indices: [Int] = []
            if shapeIndex < indexBlocks.count {
                let raw = indexBlocks[shapeIndex].split(whereSeparator: {
                    $0 == " " || $0 == "\n" || $0 == "\r" || $0 == "\t" || $0 == ","
                }).compactMap { Int($0) }
                var face: [Int] = []
                for value in raw {
                    if value < 0 {
                        if face.count >= 3 {
                            for i in 1..<(face.count - 1) {
                                indices.append(face[0])
                                indices.append(face[i])
                                indices.append(face[i + 1])
                            }
                        }
                        face.removeAll(keepingCapacity: true)
                    } else if value < points.count {
                        face.append(value)
                    }
                }
                if face.count >= 3 {
                    for i in 1..<(face.count - 1) {
                        indices.append(face[0])
                        indices.append(face[i])
                        indices.append(face[i + 1])
                    }
                }
            } else {
                indices = Array(0..<points.count)
            }
            if indices.isEmpty { continue }
            let geometry = BufferGeometry()
            geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
            geometry.setIndex(indices)
            geometry.computeVertexNormals()
            geometry.computeBoundingBox()
            geometry.computeBoundingSphere()
            let material = MeshStandardMaterial()
            material.name = "VRMLDefault"
            let mesh = Mesh(geometry, material)
            mesh.name = "Shape"
            root.add(mesh)
        }
        return root
    }

    private func matches(in text: String, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else {
            return []
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, options: [], range: range).compactMap { match in
            guard match.numberOfRanges > 1, let range = Range(match.range(at: 1), in: text) else { return nil }
            return String(text[range])
        }
    }
}
