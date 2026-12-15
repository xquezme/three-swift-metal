import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Errors thrown by `VTKLoader`.
public enum VTKLoaderError: Error, LocalizedError, Sendable, Equatable {
    case invalidHeader
    case missingField(String)
    case invalidData
    case unsupportedFormat

    public var errorDescription: String? {
        switch self {
        case .invalidHeader: return "VTKLoader: Invalid VTK header."
        case .missingField(let field): return "VTKLoader: Missing VTK section \(field)."
        case .invalidData: return "VTKLoader: Invalid VTK data."
        case .unsupportedFormat: return "VTKLoader: Unsupported VTK encoding."
        }
    }
}

/// Loads legacy ASCII VTK geometry into `BufferGeometry`.
///
/// ```js
/// const loader = new VTKLoader();
/// const geometry = loader.parse( data );
/// ```
///
/// ```swift
/// let loader = VTKLoader()
/// let geometry = try loader.parse(data)
/// ```
@MainActor
open class VTKLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads a VTK file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                let data: Data?
                if let value = payload as? Data {
                    data = value
                } else if let text = payload as? String {
                    data = Data(text.utf8)
                } else if let value = payload as? TypedArray {
                    data = Data(value.toArray().map { UInt8(truncatingIfNeeded: Int($0)) })
                } else {
                    data = nil
                }
                guard let data else {
                    onError?(VTKLoaderError.invalidData)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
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
        let onGeometry: ((BufferGeometry) -> Void)? = onLoad.map { handler in { geometry in handler(geometry) } }
        load(url, onGeometry, onProgress, onError)
    }

    /// Parses a legacy ASCII VTK geometry payload.
    public func parse(_ data: Data) throws -> BufferGeometry {
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else {
            throw VTKLoaderError.invalidHeader
        }
        return try parse(text)
    }

    /// Parses legacy ASCII VTK text into a geometry.
    public func parse(_ text: String) throws -> BufferGeometry {
        let lines = text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }).map {
            $0.trimmingCharacters(in: .whitespaces)
        }
        guard let first = lines.first, first.hasPrefix("# vtk DataFile") else {
            throw VTKLoaderError.invalidHeader
        }
        var points: [Vector3] = []
        var cells: [[Int]] = []
        var normals: [Vector3]?
        var colors: [Vector3]?
        var index = 0
        while index < lines.count {
            let line = lines[index]
            let lower = line.lowercased()
            if lower.hasPrefix("datatype") && !lower.contains("ascii") {
                throw VTKLoaderError.unsupportedFormat
            }
            if lower.hasPrefix("points ") {
                let parts = line.split(separator: " ")
                guard parts.count >= 2, let count = Int(parts[1]) else { throw VTKLoaderError.invalidData }
                index += 1
                var read = 0
                while read < count * 3 && index < lines.count {
                    let nums = lines[index].split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap {
                        CGFloat($0)
                    }
                    var n = 0
                    while n + 2 < nums.count && read % 3 == 0 && read < count * 3 {
                        points.append(Vector3(nums[n], nums[n + 1], nums[n + 2]))
                        n += 3
                        read += 3
                    }
                    index += 1
                }
                if points.count != count { throw VTKLoaderError.invalidData }
                continue
            }
            if lower.hasPrefix("polygons ") || lower.hasPrefix("triangles ") || lower.hasPrefix("vertices ")
                || lower.hasPrefix("lines ") || lower.hasPrefix("polys ")
            {
                let parts = line.split(separator: " ")
                guard parts.count >= 2, let count = Int(parts[1]) else { throw VTKLoaderError.invalidData }
                index += 1
                var read = 0
                while read < count && index < lines.count {
                    let nums = lines[index].split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap { Int($0) }
                    if nums.count >= 2 {
                        let vertexCount = nums[0]
                        if vertexCount > 0 && nums.count >= vertexCount + 1 {
                            cells.append(Array(nums[1..<(1 + vertexCount)]))
                            read += 1
                            if read >= count { break }
                        }
                    }
                    index += 1
                }
                continue
            }
            if lower.hasPrefix("normals ") {
                let parts = line.split(separator: " ")
                guard parts.count >= 2, let count = Int(parts[1]) else { throw VTKLoaderError.invalidData }
                index += 1
                var values: [Vector3] = []
                var read = 0
                while values.count < count && index < lines.count {
                    let nums = lines[index].split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap {
                        CGFloat($0)
                    }
                    var n = 0
                    while n + 2 < nums.count && values.count < count {
                        values.append(Vector3(nums[n], nums[n + 1], nums[n + 2]))
                        n += 3
                    }
                    index += 1
                    read += 1
                }
                if !values.isEmpty { normals = values }
                continue
            }
            if lower.hasPrefix("scalars ") || lower.hasPrefix("colors ") {
                let parts = line.split(separator: " ")
                guard parts.count >= 2, let count = Int(parts[1]) else { throw VTKLoaderError.invalidData }
                index += 1
                var values: [CGFloat] = []
                while values.count < count * 3 && index < lines.count {
                    let nums = lines[index].split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap {
                        CGFloat($0)
                    }
                    values.append(contentsOf: nums)
                    index += 1
                }
                if values.count >= count * 3 {
                    colors = stride(from: 0, to: count * 3, by: 3).map {
                        Vector3(values[$0], values[$0 + 1], values[$0 + 2])
                    }
                }
                continue
            }
            index += 1
        }
        guard !points.isEmpty else { throw VTKLoaderError.missingField("POINTS") }
        let positions = points.flatMap { [$0.x, $0.y, $0.z] }
        let triangles = triangulate(cells)
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setIndex(triangles)
        if let normals, normals.count == points.count {
            var out: [CGFloat] = []
            for cell in cells {
                for vertex in cell where vertex < normals.count {
                    let normal = normals[vertex]
                    out.append(contentsOf: [normal.x, normal.y, normal.z])
                }
            }
            if out.count == triangles.count * 9 {
                geometry.setAttribute("normal", Float32BufferAttribute(out, 3))
            } else {
                geometry.computeVertexNormals()
            }
        } else {
            geometry.computeVertexNormals()
        }
        if let colors, colors.count == points.count {
            var out: [CGFloat] = []
            for cell in cells {
                for vertex in cell where vertex < colors.count {
                    let color = colors[vertex]
                    out.append(contentsOf: [color.x, color.y, color.z])
                }
            }
            if out.count == triangles.count * 9 {
                geometry.setAttribute("color", Float32BufferAttribute(out, 3))
            }
        }
        geometry.computeBoundingBox()
        geometry.computeBoundingSphere()
        return geometry
    }

    private func triangulate(_ cells: [[Int]]) -> [Int] {
        var result: [Int] = []
        for cell in cells where cell.count >= 3 {
            if cell.count == 3 {
                result.append(contentsOf: cell)
            } else {
                for i in 1..<(cell.count - 1) {
                    result.append(cell[0])
                    result.append(cell[i])
                    result.append(cell[i + 1])
                }
            }
        }
        return result
    }
}
