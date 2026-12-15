import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private struct GCodeState {
    var x: CGFloat = 0
    var y: CGFloat = 0
    var z: CGFloat = 0
    var e: CGFloat = 0
    var f: CGFloat = 0
    var extruding: Bool = false
    var relative: Bool = false
    var extrusionOverride: Bool = false
    var extrusionRelative: Bool = false
}

private struct GCodeLayer {
    var z: CGFloat
    var vertex: [CGFloat] = []
    var pathVertex: [CGFloat] = []
}

/// Loads G-code toolpaths into a `Group` of line segments.
///
/// Linear `G0`/`G1` moves are collected into layers by Z height. Extruding
/// segments use the `"extruded"` green material and travel moves use the
/// `"path"` red material. Absolute/relative positioning (`G90`/`G91`) and
/// extrusion overrides (`M82`/`M83`) are supported; arcs are skipped. The
/// returned group is named `"gcode"` and rotated by `-π/2` around X.
///
/// ```js
/// const loader = new GCodeLoader();
/// const object = await loader.loadAsync( 'models/gcode/benchy.gcode' );
/// scene.add( object );
/// ```
///
/// ```swift
/// let loader = GCodeLoader()
/// let object = try await loader.loadAsync("models/gcode/benchy.gcode") as? Group
/// scene.add(object ?? Group())
/// ```
@MainActor
open class GCodeLoader: Loader {
    /// Whether each layer is emitted as its own line pair instead of one merged pair.
    public var splitLayer: Bool = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a G-code file from the given URL.
    ///
    /// ```js
    /// loader.load( 'toolpath.gcode', ( object ) => scene.add( object ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("toolpath.gcode") { object in
    ///     scene.add(object)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((Group) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { object in callback(object) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a G-code file asynchronously.
    ///
    /// ```js
    /// const object = await loader.loadAsync( 'toolpath.gcode' );
    /// ```
    ///
    /// ```swift
    /// let object = try await loader.loadAsync("toolpath.gcode") as? Group
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Group?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { object in
                    result = object
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("GCodeLoader: No object was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses G-code text and returns a group of line segments.
    ///
    /// ```js
    /// const object = loader.parse( text );
    /// ```
    ///
    /// ```swift
    /// let object = try loader.parse(text)
    /// ```
    public func parse(_ text: String) throws -> Group {
        var state = GCodeState()
        var layers: [GCodeLayer] = []
        var currentLayer: GCodeLayer?

        let pathMaterial = LineBasicMaterial(parameters: .init(color: 0xFF0000))
        pathMaterial.name = "path"
        let extrudingMaterial = LineBasicMaterial(parameters: .init(color: 0x00FF00))
        extrudingMaterial.name = "extruded"

        func newLayer(_ line: GCodeState) {
            currentLayer = GCodeLayer(z: line.z)
            layers.append(GCodeLayer(z: line.z))
        }

        func addSegment(_ first: GCodeState, _ second: GCodeState) {
            if currentLayer == nil {
                newLayer(first)
            }
            if state.extruding {
                layers[layers.count - 1].vertex.append(first.x)
                layers[layers.count - 1].vertex.append(first.y)
                layers[layers.count - 1].vertex.append(first.z)
                layers[layers.count - 1].vertex.append(second.x)
                layers[layers.count - 1].vertex.append(second.y)
                layers[layers.count - 1].vertex.append(second.z)
            } else {
                layers[layers.count - 1].pathVertex.append(first.x)
                layers[layers.count - 1].pathVertex.append(first.y)
                layers[layers.count - 1].pathVertex.append(first.z)
                layers[layers.count - 1].pathVertex.append(second.x)
                layers[layers.count - 1].pathVertex.append(second.y)
                layers[layers.count - 1].pathVertex.append(second.z)
            }
            currentLayer = layers[layers.count - 1]
        }

        func absolute(_ previous: CGFloat, _ value: CGFloat) -> CGFloat {
            state.relative ? previous + value : value
        }

        func absoluteExtrusion(_ previous: CGFloat, _ value: CGFloat) -> CGFloat {
            let relative = state.extrusionOverride ? state.extrusionRelative : state.relative
            return relative ? previous + value : value
        }

        for rawLine in text.split(omittingEmptySubsequences: false, whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let lineText: String
            if let comment = rawLine.firstIndex(of: ";") {
                lineText = String(rawLine[..<comment])
            } else {
                lineText = String(rawLine)
            }
            let tokens = lineText.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            guard !tokens.isEmpty else { continue }
            let command = tokens[0].uppercased()
            var arguments: [String: CGFloat] = [:]
            for token in tokens.dropFirst() {
                guard let first = token.first else { continue }
                let key = String(first).lowercased()
                if let value = Double(token.dropFirst()) {
                    arguments[key] = CGFloat(value)
                }
            }

            if command == "G0" || command == "G1" {
                var line = state
                if let x = arguments["x"] { line.x = absolute(state.x, x) }
                if let y = arguments["y"] { line.y = absolute(state.y, y) }
                if let z = arguments["z"] { line.z = absolute(state.z, z) }
                if let e = arguments["e"] { line.e = absoluteExtrusion(state.e, e) }
                if let f = arguments["f"] { line.f = absolute(state.f, f) }

                if line.e > state.e {
                    state.extruding = true
                    if currentLayer == nil || line.z != currentLayer?.z {
                        newLayer(line)
                    }
                }
                addSegment(state, line)
                state = line
            } else if command == "G2" || command == "G3" {
                continue
            } else if command == "G90" {
                state.relative = false
                state.extrusionOverride = false
            } else if command == "G91" {
                state.relative = true
                state.extrusionOverride = false
            } else if command == "M82" {
                state.extrusionOverride = true
                state.extrusionRelative = false
            } else if command == "M83" {
                state.extrusionOverride = true
                state.extrusionRelative = true
            } else if command == "G92" {
                if let x = arguments["x"] { state.x = x }
                if let y = arguments["y"] { state.y = y }
                if let z = arguments["z"] { state.z = z }
                if let e = arguments["e"] { state.e = e }
            }
        }

        let object = Group()
        object.name = "gcode"

        func addObject(vertex: [CGFloat], extruding: Bool, index: Int) {
            let geometry = BufferGeometry()
            geometry.setAttribute("position", Float32BufferAttribute(vertex, 3))
            let segments = LineSegments(geometry, extruding ? extrudingMaterial : pathMaterial)
            segments.name = "layer\(index)"
            object.add(segments)
        }

        if splitLayer {
            for (index, layer) in layers.enumerated() {
                addObject(vertex: layer.vertex, extruding: true, index: index)
                addObject(vertex: layer.pathVertex, extruding: false, index: index)
            }
        } else {
            var vertex: [CGFloat] = []
            var pathVertex: [CGFloat] = []
            for layer in layers {
                vertex.append(contentsOf: layer.vertex)
                pathVertex.append(contentsOf: layer.pathVertex)
            }
            addObject(vertex: vertex, extruding: true, index: layers.count)
            addObject(vertex: pathVertex, extruding: false, index: layers.count)
        }

        object.rotation.set(-CGFloat.pi / 2, 0, 0)
        return object
    }

    /// Parses G-code bytes and returns a group of line segments.
    public func parse(_ data: Data) throws -> Group {
        try parse(String(decoding: data, as: UTF8.self))
    }

    /// Parses G-code data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return try? parse(text)
        }
        if let data = data as? Data {
            return try? parse(data)
        }
        return nil
    }

    private func startLoad(
        _ url: String,
        onLoad: ((Group) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    let error = LoaderError("GCodeLoader: Expected text data for \"\(url)\".")
                    onError?(error)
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
}
