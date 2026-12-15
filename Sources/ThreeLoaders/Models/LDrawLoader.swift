import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private struct LDrawLineParser {
    private let characters: [Character]
    private var index: Int = 0

    init(_ line: String) {
        characters = Array(line)
    }

    private mutating func seekNonSpace() {
        while index < characters.count, characters[index] == " " || characters[index] == "\t" {
            index += 1
        }
    }

    mutating func getToken() -> String? {
        seekNonSpace()
        guard index < characters.count else { return nil }
        let start = index
        while index < characters.count, characters[index] != " " && characters[index] != "\t" {
            index += 1
        }
        return String(characters[start..<index])
    }

    mutating func getVector() -> Vector3? {
        guard let xText = getToken(), let yText = getToken(), let zText = getToken(),
            let x = CGFloat(xText), let y = CGFloat(yText), let z = CGFloat(zText)
        else { return nil }
        return Vector3(x, y, z)
    }

    mutating func getRemainingString() -> String {
        seekNonSpace()
        guard index < characters.count else { return "" }
        let rest = String(characters[index...])
        index = characters.count
        return rest.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    mutating func isAtTheEnd() -> Bool {
        seekNonSpace()
        return index >= characters.count
    }
}

private struct LDrawFace {
    var colorCode: String
    var vertices: [Vector3]
    var doubleSided: Bool
}

private struct LDrawSegment {
    var colorCode: String
    var vertices: [Vector3]
}

private struct LDrawConditionalSegment {
    var colorCode: String
    var vertices: [Vector3]
    var controlPoints: [Vector3]
}

private struct LDrawSubobject {
    var colorCode: String
    var matrix: Matrix4
    var fileName: String
    var inverted: Bool
    var startingBuildingStep: Bool
}

private final class LDrawParsedFile {
    var faces: [LDrawFace] = []
    var lineSegments: [LDrawSegment] = []
    var conditionalSegments: [LDrawConditionalSegment] = []
    var subobjects: [LDrawSubobject] = []
    var type: String = ""
    var category: String?
    var keywords: [String]?
    var author: String?
    var startingBuildingStep: Bool = false
    var materials: [String: Material] = [:]

    func clone() -> LDrawParsedFile {
        let copy = LDrawParsedFile()
        copy.faces = faces.map {
            LDrawFace(colorCode: $0.colorCode, vertices: $0.vertices, doubleSided: $0.doubleSided)
        }
        copy.lineSegments = lineSegments.map { LDrawSegment(colorCode: $0.colorCode, vertices: $0.vertices) }
        copy.conditionalSegments = conditionalSegments.map {
            LDrawConditionalSegment(colorCode: $0.colorCode, vertices: $0.vertices, controlPoints: $0.controlPoints)
        }
        copy.subobjects = subobjects
        copy.type = type
        copy.category = category
        copy.keywords = keywords
        copy.author = author
        copy.startingBuildingStep = startingBuildingStep
        copy.materials = materials
        return copy
    }
}

/// Loads LDraw models (`.ldr`, `.dat`) into a `Group`.
///
/// The loader parses the LDraw line format, embedded `0 FILE` subparts, color
/// directives (`0 !COLOUR`), BFC winding, building steps, faces, line segments,
/// and conditional line segments. Primitives are merged into parent geometry;
/// parts become nested groups with decomposed transforms. External subobject
/// files are resolved from `partsLibraryPath` through `FileLoader` when
/// loading asynchronously or from the parts cache.
///
/// ```js
/// const loader = new LDrawLoader();
/// loader.setPartsLibraryPath( './parts/' );
/// loader.setConditionalLineMaterial( ConditionalLineMaterial );
/// await loader.preloadMaterials( 'colors.ldconfig' );
///
/// const group = await loader.loadAsync( 'models/ldraw/officialLibrary/models/car.ldr' );
/// scene.add( group );
/// ```
///
/// ```swift
/// let loader = LDrawLoader()
/// loader.setPartsLibraryPath("./parts/")
/// try await loader.preloadMaterials("colors.ldconfig")
///
/// let group = try await loader.loadAsync("models/ldraw/car.ldr") as? Group
/// scene.add(group ?? Group())
/// ```
@MainActor
open class LDrawLoader: Loader {
    public static let MAIN_COLOUR_CODE = "16"
    public static let MAIN_EDGE_COLOUR_CODE = "24"
    public static let COLOUR_CODE_PREFIX = "0x2"

    /// The materials created from color directives and defaults.
    public var materials: [Material] = []
    /// Materials keyed by their LDraw color code.
    public var materialLibrary: [String: Material] = [:]
    /// Whether shared vertices should use continuously smoothed normals.
    ///
    /// Retained for API compatibility with Three.js; the current mesh builder
    /// emits flat per-face normals.
    public var smoothNormals: Bool = true
    /// Base path used to request external part files.
    public var partsLibraryPath: String = ""
    /// Optional filename remapping applied before resolving subobjects.
    public var fileMap: [String: String] = [:]

    /// Material used for faces with an unknown color code.
    public var missingColorMaterial: MeshStandardMaterial = {
        let material = MeshStandardMaterial()
        material.roughness = 0.3
        material.metalness = 0
        material.color.setStyle("#FF00FF", SRGBColorSpace)
        material.name = "__DEFAULT"
        return material
    }()
    /// Edge material used for lines with an unknown color code.
    public var missingEdgeColorMaterial: LineBasicMaterial = {
        let material = LineBasicMaterial()
        material.color.setStyle("#FF00FF", SRGBColorSpace)
        material.name = "__DEFAULT"
        return material
    }()

    private var edgeMaterialCache: [ObjectIdentifier: LineBasicMaterial] = [:]
    private var parsedFiles: [String: LDrawParsedFile] = [:]
    private var conditionalLineMaterialType: LineBasicMaterial.Type = LineBasicMaterial.self
    private var edgeCache: [ObjectIdentifier: LineBasicMaterial] = [:]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the base path for the parts library and returns the loader.
    public func setPartsLibraryPath(_ path: String) -> Self {
        partsLibraryPath = path
        return self
    }

    /// Sets a filename remapping table and returns the loader.
    public func setFileMap(_ map: [String: String]) -> Self {
        fileMap = map
        return self
    }

    /// Sets the line material class used for conditional line segments.
    public func setConditionalLineMaterial<T: LineBasicMaterial>(_ type: T.Type) -> Self {
        conditionalLineMaterialType = type
        return self
    }

    /// Replaces the material library.
    public func setMaterials(_ materials: [Material]) -> Self {
        _ = clearMaterials()
        return addMaterials(materials)
    }

    /// Appends a list of materials to the library.
    public func addMaterials(_ materials: [Material]) -> Self {
        for material in materials {
            let code = material.userData["code"] as? String
            addMaterial(material, nil, code)
        }
        return self
    }

    /// Clears the material library and edge-material cache.
    public func clearMaterials() -> Self {
        materials.removeAll()
        materialLibrary.removeAll()
        edgeMaterialCache.removeAll()
        return self
    }

    /// Adds a material to the library, keyed by its color code.
    @discardableResult
    public func addMaterial(
        _ material: Material,
        _ name: String? = nil,
        _ code: String? = nil,
    ) -> Self {
        if let code, materialLibrary[code] != nil {
            return self
        }
        if let name { material.name = name }
        if let code {
            material.userData["code"] = code
            materialLibrary[code] = material
        }
        materials.append(material)
        return self
    }

    /// Adds the default main and edge materials and the missing-color fallbacks.
    public func addDefaultMaterials() -> Self {
        if materialLibrary[Self.MAIN_COLOUR_CODE] == nil {
            if let created = try? parseColorDirective("!COLOUR Main_Colour CODE 16 VALUE #FF8080 EDGE #333333") {
                _ = addMaterial(created.material, created.name, created.code)
            }
        }
        if materialLibrary[Self.MAIN_EDGE_COLOUR_CODE] == nil {
            if let created = try? parseColorDirective("!COLOUR Edge_Colour CODE 24 VALUE #A0A0A0 EDGE #333333") {
                _ = addMaterial(created.material, created.name, created.code)
            }
        }
        return self
    }

    /// Returns the material for a color code, including direct `0x2` colors.
    public func getMaterial(_ colorCode: String) -> Material? {
        if colorCode.hasPrefix(Self.COLOUR_CODE_PREFIX), colorCode.count >= Self.COLOUR_CODE_PREFIX.count + 6 {
            let hex = String(colorCode.dropFirst(Self.COLOUR_CODE_PREFIX.count))
            if let created = try? parseColorDirective(
                "!COLOUR Direct_Color_\(hex) CODE -1 VALUE #\(hex) EDGE #\(hex)"
            ) {
                return created.material
            }
            return nil
        }
        return materialLibrary[colorCode] ?? missingColorMaterial
    }

    /// Loads and parses an LDConfig file, adding declared colors to the library.
    ///
    /// ```js
    /// await loader.preloadMaterials( 'colors.ldconfig' );
    /// ```
    ///
    /// ```swift
    /// try await loader.preloadMaterials("colors.ldconfig")
    /// ```
    public func preloadMaterials(_ url: String) async throws {
        let fileLoader = FileLoader(manager)
        fileLoader.setPath(path)
        fileLoader.setResponseType("")
        let payload: Any
        do {
            payload = try await fileLoader.loadAsync(url)
        } catch {
            throw LoaderError("LDrawLoader: Unable to load materials from \"\(url)\": \(error).")
        }
        let text: String
        if let string = payload as? String {
            text = string
        } else if let data = payload as? Data {
            text = String(decoding: data, as: UTF8.self)
        } else {
            throw LoaderError("LDrawLoader: Unexpected material file contents for \"\(url)\".")
        }
        for line in text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if let range = trimmed.range(of: "!COLOUR ") {
                do {
                    _ = try parseColorDirective(String(trimmed[range.lowerBound...]))
                } catch {
                    throw LoaderError("LDrawLoader: Invalid color directive: \(trimmed)")
                }
            }
        }
    }

    /// Starts loading an LDraw file from the given URL.
    ///
    /// ```js
    /// loader.load( 'car.ldr', ( group ) => scene.add( group ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("car.ldr") { group in
    ///     scene.add(group)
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
            onLoad: onLoad.map { callback in { group in callback(group) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an LDraw file asynchronously, fetching external parts as needed.
    ///
    /// ```js
    /// const group = await loader.loadAsync( 'car.ldr' );
    /// ```
    ///
    /// ```swift
    /// let group = try await loader.loadAsync("car.ldr") as? Group
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        if materialLibrary[Self.MAIN_COLOUR_CODE] == nil {
            _ = addDefaultMaterials()
        }
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        let payload = try await fileLoader.loadAsync(url, onProgress)
        guard let text = payload as? String else {
            throw LoaderError("LDrawLoader: Expected text LDraw data for \"\(url)\".")
        }
        let mainInfo = try parseDocument(text)
        try await resolveMissingSubobjects(mainInfo, sourceURL: url, depth: 0)
        let group = try buildModel(mainInfo, fileName: url, stack: [], depth: 0)
        computeBuildingSteps(group)
        return group
    }

    /// Parses LDraw text and returns the resulting group.
    ///
    /// ```js
    /// const group = loader.parse( ldrawText );
    /// ```
    ///
    /// ```swift
    /// let group = try loader.parse(ldrawText)
    /// ```
    public func parse(_ text: String) throws -> Group {
        if materialLibrary[Self.MAIN_COLOUR_CODE] == nil {
            _ = addDefaultMaterials()
        }
        let mainInfo = try parseDocument(text)
        let group = try buildModel(mainInfo, fileName: "", stack: [], depth: 0)
        computeBuildingSteps(group)
        return group
    }

    /// Parses LDraw data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let text = data as? String else { return nil }
        return try? parse(text)
    }

    // MARK: - Parsing

    private func parseDocument(_ text: String) throws -> LDrawParsedFile {
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: { $0 == "\n" || $0 == "\r" })
        var mainLines: [String] = []
        var embeddedName: String?
        var embeddedLines: [String] = []
        var index = 0

        func finishEmbedded() {
            guard let name = embeddedName else { return }
            let key = name.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\\", with: "/")
                .lowercased()
            if !key.isEmpty {
                if let parsed = try? parseFile(embeddedLines.joined(separator: "\n"), fileName: name) {
                    parsedFiles[key] = parsed
                }
            }
            embeddedName = nil
            embeddedLines = []
        }

        for rawLine in lines {
            let line = String(rawLine)
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("0 FILE ") {
                if index > 0 {
                    finishEmbedded()
                    if embeddedName == nil {
                        embeddedName = String(trimmed.dropFirst(7))
                    }
                }
                if embeddedName == nil {
                    mainLines.append(line)
                } else {
                    embeddedLines.append(line)
                }
            } else if embeddedName != nil {
                embeddedLines.append(line)
            } else {
                mainLines.append(line)
            }
            index += 1
        }
        finishEmbedded()

        return try parseFile(mainLines.joined(separator: "\n"), fileName: "")
    }

    private func parseFile(_ text: String, fileName: String) throws -> LDrawParsedFile {
        let info = LDrawParsedFile()
        var bfcCertified = false
        var bfcCcw = true
        var bfcCull = true
        var bfcInvertNext = false

        for rawLine in text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let line = String(rawLine).trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            var parser = LDrawLineParser(line)
            guard let typeToken = parser.getToken(), let lineType = Int(typeToken) else {
                throw LoaderError("LDrawLoader: Invalid line type in \"\(line)\".")
            }

            switch lineType {
            case 0:
                let meta = parser.getRemainingString()
                if meta.hasPrefix("!LDRAW_ORG ") {
                    info.type = String(meta.dropFirst(11)).trimmingCharacters(in: .whitespaces)
                } else if meta.hasPrefix("!COLOUR ") {
                    let created = try parseColorDirective(meta)
                    info.materials[created.code] = created.material
                } else if meta.hasPrefix("!CATEGORY ") {
                    info.category = String(meta.dropFirst(10)).trimmingCharacters(in: .whitespaces)
                } else if meta.hasPrefix("!KEYWORDS ") {
                    let keywords = String(meta.dropFirst(10)).split(separator: ",").map {
                        $0.trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                    info.keywords = keywords
                } else if meta.hasPrefix("Author:") {
                    info.author = String(meta.dropFirst(7)).trimmingCharacters(in: .whitespaces)
                } else if meta == "STEP" {
                    info.startingBuildingStep = true
                } else if meta.hasPrefix("BFC ") {
                    let tokens = meta.dropFirst(4).split(whereSeparator: { $0.isWhitespace }).map(String.init)
                    for token in tokens {
                        switch token {
                        case "CERTIFY":
                            bfcCertified = true
                            bfcCull = true
                            bfcCcw = true
                        case "CCW": bfcCcw = true
                        case "CW": bfcCcw = false
                        case "INVERTNEXT": bfcInvertNext = true
                        case "NOCLIP": bfcCull = false
                        case "CLIP": bfcCull = true
                        case "NOINVERT": bfcInvertNext = false
                        default: break
                        }
                    }
                }
            case 1:
                guard let colorCode = parser.getToken(),
                    let position = parser.getVector(),
                    let m0 = parser.getToken().flatMap(cgFloatFromString),
                    let m1 = parser.getToken().flatMap(cgFloatFromString),
                    let m2 = parser.getToken().flatMap(cgFloatFromString),
                    let m3 = parser.getToken().flatMap(cgFloatFromString),
                    let m4 = parser.getToken().flatMap(cgFloatFromString),
                    let m5 = parser.getToken().flatMap(cgFloatFromString),
                    let m6 = parser.getToken().flatMap(cgFloatFromString),
                    let m7 = parser.getToken().flatMap(cgFloatFromString),
                    let m8 = parser.getToken().flatMap(cgFloatFromString)
                else {
                    throw LoaderError("LDrawLoader: Invalid subobject line \"\(line)\".")
                }
                var subobjectFileName = parser.getRemainingString().replacingOccurrences(of: "\\", with: "/")
                if let mapped = fileMap[subobjectFileName] {
                    subobjectFileName = mapped
                }
                var matrix = Matrix4()
                matrix.set(
                    m0,
                    m1,
                    m2,
                    position.x,
                    m3,
                    m4,
                    m5,
                    position.y,
                    m6,
                    m7,
                    m8,
                    position.z,
                    0,
                    0,
                    0,
                    1,
                )
                info.subobjects.append(
                    LDrawSubobject(
                        colorCode: colorCode,
                        matrix: matrix,
                        fileName: subobjectFileName,
                        inverted: bfcInvertNext,
                        startingBuildingStep: info.startingBuildingStep,
                    )
                )
                info.startingBuildingStep = false
                bfcInvertNext = false
            case 2:
                guard let colorCode = parser.getToken(),
                    let v0 = parser.getVector(),
                    let v1 = parser.getVector()
                else {
                    throw LoaderError("LDrawLoader: Invalid line segment \"\(line)\".")
                }
                info.lineSegments.append(LDrawSegment(colorCode: colorCode, vertices: [v0, v1]))
            case 5:
                guard let colorCode = parser.getToken(),
                    let v0 = parser.getVector(),
                    let v1 = parser.getVector(),
                    let c0 = parser.getVector(),
                    let c1 = parser.getVector()
                else {
                    throw LoaderError("LDrawLoader: Invalid conditional line segment \"\(line)\".")
                }
                info.conditionalSegments.append(
                    LDrawConditionalSegment(
                        colorCode: colorCode,
                        vertices: [v0, v1],
                        controlPoints: [c0, c1],
                    )
                )
            case 3, 4:
                let vertexCount = lineType == 3 ? 3 : 4
                guard let colorCode = parser.getToken() else {
                    throw LoaderError("LDrawLoader: Missing face color code \"\(line)\".")
                }
                var vertices: [Vector3] = []
                for _ in 0..<vertexCount {
                    guard let vertex = parser.getVector() else {
                        throw LoaderError("LDrawLoader: Invalid face vertex \"\(line)\".")
                    }
                    vertices.append(vertex)
                }
                if !bfcCcw {
                    vertices.reverse()
                }
                let doubleSided = !bfcCertified || !bfcCull
                info.faces.append(
                    LDrawFace(
                        colorCode: colorCode,
                        vertices: vertices,
                        doubleSided: doubleSided,
                    )
                )
            default:
                throw LoaderError("LDrawLoader: Unknown line type \(lineType).")
            }
        }
        return info
    }

    private func parseColorDirective(
        _ text: String
    ) throws -> (code: String, name: String, material: MeshStandardMaterial) {
        var directive = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if directive.hasPrefix("0 ") {
            directive = String(directive.dropFirst(2)).trimmingCharacters(in: .whitespaces)
        }
        guard directive.hasPrefix("!COLOUR ") else {
            throw LoaderError("LDrawLoader: Invalid color directive \"\(text)\".")
        }
        let tokens = directive.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard tokens.count > 1 else {
            throw LoaderError("LDrawLoader: Invalid color directive \"\(text)\".")
        }
        let name = tokens[1]
        var code: String?
        var valueHex: String?
        var edgeHex: String?
        var alpha: CGFloat = 1
        var index = 2
        while index + 1 < tokens.count {
            switch tokens[index] {
            case "CODE":
                code = tokens[index + 1]
                index += 2
            case "VALUE":
                valueHex = tokens[index + 1].trimmingCharacters(in: CharacterSet(charactersIn: "#"))
                index += 2
            case "EDGE":
                edgeHex = tokens[index + 1].trimmingCharacters(in: CharacterSet(charactersIn: "#"))
                index += 2
            case "ALPHA":
                alpha = (CGFloat(tokens[index + 1]) ?? 255) / 255
                index += 2
            case "LUMINANCE", "CHROME", "PEARLESCENT", "RUBBER", "MATTE_METALLIC", "METAL":
                index += tokens[index] == "LUMINANCE" ? 2 : 1
            default:
                index += 1
            }
        }
        guard let code else {
            throw LoaderError("LDrawLoader: Color directive is missing CODE.")
        }
        guard let valueHex, valueHex.count == 6 else {
            throw LoaderError("LDrawLoader: Color directive is missing VALUE.")
        }
        let edgeColor = edgeHex ?? valueHex

        let material = MeshStandardMaterial()
        material.roughness = 0.3
        material.metalness = 0
        material.polygonOffset = true
        material.polygonOffsetFactor = 1
        material.polygonOffsetUnits = 1
        material.color.setStyle("#\(valueHex)", SRGBColorSpace)
        material.name = name
        material.userData["code"] = code
        material.opacity = alpha
        material.transparent = alpha < 1

        let edgeMaterial = LineBasicMaterial()
        edgeMaterial.color.setStyle("#\(edgeColor)", SRGBColorSpace)
        edgeMaterial.polygonOffset = true
        edgeMaterial.polygonOffsetFactor = 1
        edgeMaterial.polygonOffsetUnits = 1
        edgeMaterial.name = "\(name) - Edge"
        edgeMaterial.userData["code"] = code
        edgeMaterialCache[ObjectIdentifier(material)] = edgeMaterial

        material.userData["edgeMaterial"] = edgeMaterial
        _ = addMaterial(material, name, code)
        return (code, name, material)
    }

    // MARK: - Subobject resolution

    private func subobjectKey(_ fileName: String) -> String {
        var name = fileName.replacingOccurrences(of: "\\", with: "/")
        if let mapped = fileMap[name] {
            name = mapped
        }
        return name.lowercased()
    }

    private func resolveMissingSubobjects(
        _ info: LDrawParsedFile,
        sourceURL: String,
        depth: Int,
    ) async throws {
        guard depth < 64 else {
            throw LoaderError("LDrawLoader: Subobject nesting is too deep.")
        }
        for subobject in info.subobjects {
            let key = subobjectKey(subobject.fileName)
            let file: LDrawParsedFile
            if let cached = parsedFiles[key] {
                file = cached
            } else {
                let candidates = candidateFileNames(subobject.fileName)
                var loadedText: String?
                for candidate in candidates {
                    let fileLoader = FileLoader(manager)
                    fileLoader.setCache(cache)
                    fileLoader.setPath(partsLibraryPath)
                    fileLoader.setResponseType("")
                    fileLoader.setRequestHeader(requestHeader)
                    fileLoader.setWithCredentials(withCredentials)
                    if let payload = try? await fileLoader.loadAsync(candidate) {
                        if let text = payload as? String {
                            loadedText = text
                            break
                        }
                    }
                }
                if loadedText == nil, !partsLibraryPath.isEmpty {
                    let baseDirectory = (sourceURL as NSString).deletingLastPathComponent
                    for candidate in candidates {
                        let fullPath = baseDirectory.isEmpty ? candidate : baseDirectory + "/" + candidate
                        if let payload = try? await FileLoader(manager).loadAsync(fullPath),
                            let text = payload as? String
                        {
                            loadedText = text
                            break
                        }
                    }
                }
                guard let loadedText else {
                    throw LoaderError("LDrawLoader: Failed to load subobject \"\(subobject.fileName)\".")
                }
                if let parsed = try? parseFile(loadedText, fileName: subobject.fileName) {
                    parsedFiles[key] = parsed
                    file = parsed
                } else {
                    file = try parseFile(loadedText, fileName: subobject.fileName)
                    parsedFiles[key] = file
                }
            }
            try await resolveMissingSubobjects(file, sourceURL: sourceURL, depth: depth + 1)
        }
    }

    private func candidateFileNames(_ fileName: String) -> [String] {
        let normalized = fileName.replacingOccurrences(of: "\\", with: "/")
        let lower = normalized.lowercased()
        var names: [String] = [normalized]
        for candidate in [normalized, lower] {
            names.append(candidate)
            names.append("parts/\(candidate)")
            names.append("p/\(candidate)")
            names.append("models/\(candidate)")
            names.append("s/\(candidate)")
            names.append("parts/s/\(candidate)")
            names.append("parts/LDraw/\(candidate)")
        }
        var seen = Set<String>()
        return names.filter { seen.insert($0).inserted }
    }

    // MARK: - Building

    private func isPrimitive(_ type: String) -> Bool {
        let lower = type.lowercased()
        return lower.contains("primitive") || lower == "subpart"
    }

    private func buildModel(
        _ info: LDrawParsedFile,
        fileName: String,
        stack: [String],
        depth: Int,
    ) throws -> Group {
        guard depth < 64 else {
            throw LoaderError("LDrawLoader: Subobject nesting is too deep.")
        }
        let group = Group()
        let working = info.clone()
        var materialScope = info.materials

        for subobject in working.subobjects {
            let key = subobjectKey(subobject.fileName)
            guard let cached = parsedFiles[key] else {
                throw LoaderError("LDrawLoader: Missing subobject \"\(subobject.fileName)\".")
            }
            guard !stack.contains(key) else {
                throw LoaderError("LDrawLoader: Cyclic subobject reference at \"\(subobject.fileName)\".")
            }
            let subInfo = cached.clone()
            materialScope.merge(subInfo.materials) { current, _ in current }

            if isPrimitive(subInfo.type) {
                let matrix = subobject.matrix
                let matrixScaleInverted = matrix.determinant() < 0
                let reverseWinding = matrixScaleInverted != subobject.inverted
                let colorCode = subobject.colorCode
                let lineColorCode = colorCode == Self.MAIN_COLOUR_CODE ? Self.MAIN_EDGE_COLOUR_CODE : colorCode

                for var face in subInfo.faces {
                    var vertices = face.vertices.map { vertex -> Vector3 in
                        var transformed = vertex
                        transformed.applyMatrix4(matrix)
                        return transformed
                    }
                    if reverseWinding { vertices.reverse() }
                    if face.colorCode == Self.MAIN_COLOUR_CODE {
                        face.colorCode = colorCode
                    }
                    face.vertices = vertices
                    working.faces.append(face)
                }
                for segment in subInfo.lineSegments {
                    let vertices = segment.vertices.map { vertex -> Vector3 in
                        var transformed = vertex
                        transformed.applyMatrix4(matrix)
                        return transformed
                    }
                    var segmentColor = segment.colorCode
                    if segmentColor == Self.MAIN_EDGE_COLOUR_CODE {
                        segmentColor = lineColorCode
                    } else if segmentColor == Self.MAIN_COLOUR_CODE {
                        segmentColor = colorCode
                    }
                    working.lineSegments.append(LDrawSegment(colorCode: segmentColor, vertices: vertices))
                }
                for segment in subInfo.conditionalSegments {
                    let vertices = segment.vertices.map { vertex -> Vector3 in
                        var transformed = vertex
                        transformed.applyMatrix4(matrix)
                        return transformed
                    }
                    let controls = segment.controlPoints.map { vertex -> Vector3 in
                        var transformed = vertex
                        transformed.applyMatrix4(matrix)
                        return transformed
                    }
                    var segmentColor = segment.colorCode
                    if segmentColor == Self.MAIN_EDGE_COLOUR_CODE {
                        segmentColor = lineColorCode
                    } else if segmentColor == Self.MAIN_COLOUR_CODE {
                        segmentColor = colorCode
                    }
                    working.conditionalSegments.append(
                        LDrawConditionalSegment(
                            colorCode: segmentColor,
                            vertices: vertices,
                            controlPoints: controls,
                        )
                    )
                }
            } else {
                var nextStack = stack
                nextStack.append(key)
                let child = try buildModel(subInfo, fileName: subobject.fileName, stack: nextStack, depth: depth + 1)
                var position = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3()
                var decomposedMatrix = subobject.matrix
                decomposedMatrix.decompose(&position, &quaternion, &scale)
                child.position = position
                child.quaternion = quaternion
                child.scale = scale
                child.userData["startingBuildingStep"] = subobject.startingBuildingStep
                child.userData["colorCode"] = subobject.colorCode
                child.userData["fileName"] = subobject.fileName
                group.add(child)
            }
        }

        if let faceObject = createFacesObject(working.faces, materials: materialScope) {
            group.add(faceObject)
        }
        if let lineObject = createLineSegmentsObject(
            working.lineSegments,
            materials: materialScope,
            conditional: false,
        ) {
            group.add(lineObject)
        }
        if let conditionalObject = createLineSegmentsObject(
            working.conditionalSegments.map {
                LDrawConditionalSegment(
                    colorCode: $0.colorCode,
                    vertices: $0.vertices,
                    controlPoints: $0.controlPoints,
                )
            },
            materials: materialScope,
            conditional: true,
        ) {
            group.add(conditionalObject)
        }

        group.userData["fileName"] = fileName
        group.userData["author"] = info.author
        group.userData["category"] = info.category
        group.userData["keywords"] = info.keywords
        group.userData["type"] = info.type
        group.userData["isPrimitive"] = isPrimitive(info.type)
        return group
    }

    private func materialAndEdge(
        for colorCode: String,
        materials: [String: Material],
    ) -> (Material, LineBasicMaterial) {
        if let material = materials[colorCode] {
            return (material, edgeMaterial(for: material, code: colorCode))
        }
        if let material = materialLibrary[colorCode] {
            return (material, edgeMaterial(for: material, code: colorCode))
        }
        if colorCode.hasPrefix(Self.COLOUR_CODE_PREFIX), colorCode.count >= Self.COLOUR_CODE_PREFIX.count + 6,
            let direct = try? parseColorDirective(
                "!COLOUR Direct_Color_\(colorCode.dropFirst(Self.COLOUR_CODE_PREFIX.count)) CODE -1 VALUE #\(colorCode.dropFirst(Self.COLOUR_CODE_PREFIX.count)) EDGE #\(colorCode.dropFirst(Self.COLOUR_CODE_PREFIX.count))"
            )
        {
            let material = direct.material
            return (material, edgeMaterial(for: material, code: colorCode))
        }
        return (missingColorMaterial, missingEdgeColorMaterial)
    }

    private func edgeMaterial(for material: Material, code: String) -> LineBasicMaterial {
        if let cached = edgeMaterialCache[ObjectIdentifier(material)] {
            return cached
        }
        if let cached = edgeCache[ObjectIdentifier(material)] {
            return cached
        }
        let edge = LineBasicMaterial()
        if let color = (material as? MeshStandardMaterial)?.color {
            edge.color = color
        }
        edge.name = "\(material.name) - Edge"
        edge.userData["code"] = code
        edge.polygonOffset = true
        edge.polygonOffsetFactor = 1
        edge.polygonOffsetUnits = 1
        edgeCache[ObjectIdentifier(material)] = edge
        return edge
    }

    private func sortedFaces(_ faces: [LDrawFace]) -> [LDrawFace] {
        faces.enumerated().sorted { lhs, rhs in
            if lhs.element.colorCode != rhs.element.colorCode {
                return lhs.element.colorCode < rhs.element.colorCode
            }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    private func sortedSegments(_ segments: [LDrawSegment]) -> [LDrawSegment] {
        segments.enumerated().sorted { lhs, rhs in
            if lhs.element.colorCode != rhs.element.colorCode {
                return lhs.element.colorCode < rhs.element.colorCode
            }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    private func sortedConditionalSegments(_ segments: [LDrawConditionalSegment]) -> [LDrawConditionalSegment] {
        segments.enumerated().sorted { lhs, rhs in
            if lhs.element.colorCode != rhs.element.colorCode {
                return lhs.element.colorCode < rhs.element.colorCode
            }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    private func createFacesObject(
        _ faces: [LDrawFace],
        materials: [String: Material],
    ) -> Mesh? {
        guard !faces.isEmpty else { return nil }
        let ordered = sortedFaces(faces)
        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        var groups: [(colorCode: String, start: Int, count: Int)] = []
        var currentCode: String?
        var groupStart = 0

        func appendTriangle(_ a: Vector3, _ b: Vector3, _ c: Vector3, normal: Vector3) {
            positions.append(contentsOf: [a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z])
            for _ in 0..<3 {
                normals.append(contentsOf: [normal.x, normal.y, normal.z])
            }
        }

        for face in ordered {
            if currentCode != face.colorCode {
                if let currentCode {
                    groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
                }
                currentCode = face.colorCode
                groupStart = positions.count / 3
            }
            guard face.vertices.count >= 3 else { continue }
            let v0 = face.vertices[0]
            let v1 = face.vertices[1]
            let v2 = face.vertices[2]
            var normal = Vector3()
            normal.crossVectors(
                Vector3(v1.x - v0.x, v1.y - v0.y, v1.z - v0.z),
                Vector3(v2.x - v0.x, v2.y - v0.y, v2.z - v0.z),
            )
            if normal.lengthSq() > 0 {
                _ = normal.normalize()
            } else {
                normal.set(0, 1, 0)
            }
            appendTriangle(v0, v1, v2, normal: normal)
            if face.vertices.count == 4 {
                appendTriangle(v0, v2, face.vertices[3], normal: normal)
            }
            if face.doubleSided {
                let reversedNormal = Vector3(-normal.x, -normal.y, -normal.z)
                appendTriangle(v0, v2, v1, normal: reversedNormal)
                if face.vertices.count == 4 {
                    appendTriangle(v0, face.vertices[3], v2, normal: reversedNormal)
                }
            }
        }
        if let currentCode {
            groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
        }
        guard !positions.isEmpty else { return nil }

        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))

        var objectMaterials: [Material] = []
        for (index, group) in groups.enumerated() where group.count > 0 {
            geometry.addGroup(group.start, group.count, index)
            let resolved = materialAndEdge(for: group.colorCode, materials: materials).0
            objectMaterials.append(resolved)
        }
        guard !objectMaterials.isEmpty else { return nil }
        if objectMaterials.count == 1 {
            return Mesh(geometry, objectMaterials[0])
        }
        return Mesh(geometry, objectMaterials)
    }

    private func createLineSegmentsObject(
        _ segments: [LDrawSegment],
        materials: [String: Material],
        conditional: Bool,
    ) -> LineSegments? {
        guard !segments.isEmpty else { return nil }
        let ordered = sortedSegments(segments)
        var positions: [CGFloat] = []
        var groups: [(colorCode: String, start: Int, count: Int)] = []
        var currentCode: String?
        var groupStart = 0
        for segment in ordered {
            if currentCode != segment.colorCode {
                if let currentCode {
                    groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
                }
                currentCode = segment.colorCode
                groupStart = positions.count / 3
            }
            guard segment.vertices.count == 2 else { continue }
            let v0 = segment.vertices[0]
            let v1 = segment.vertices[1]
            positions.append(contentsOf: [v0.x, v0.y, v0.z, v1.x, v1.y, v1.z])
        }
        if let currentCode {
            groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
        }
        guard !positions.isEmpty else { return nil }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        var objectMaterials: [Material] = []
        for (index, group) in groups.enumerated() where group.count > 0 {
            geometry.addGroup(group.start, group.count, index)
            objectMaterials.append(materialAndEdge(for: group.colorCode, materials: materials).1)
        }
        guard !objectMaterials.isEmpty else { return nil }
        let object: LineSegments
        if objectMaterials.count == 1 {
            object = LineSegments(geometry, objectMaterials[0])
        } else {
            object = LineSegments(geometry, objectMaterials)
        }
        return object
    }

    private func createLineSegmentsObject(
        _ segments: [LDrawConditionalSegment],
        materials: [String: Material],
        conditional: Bool,
    ) -> LineSegments? {
        guard conditional else { return nil }
        guard !segments.isEmpty else { return nil }
        let ordered = sortedConditionalSegments(segments)
        var positions: [CGFloat] = []
        var control0: [CGFloat] = []
        var control1: [CGFloat] = []
        var directions: [CGFloat] = []
        var groups: [(colorCode: String, start: Int, count: Int)] = []
        var currentCode: String?
        var groupStart = 0
        for segment in ordered {
            if currentCode != segment.colorCode {
                if let currentCode {
                    groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
                }
                currentCode = segment.colorCode
                groupStart = positions.count / 3
            }
            guard segment.vertices.count == 2, segment.controlPoints.count == 2 else { continue }
            let v0 = segment.vertices[0]
            let v1 = segment.vertices[1]
            let c0 = segment.controlPoints[0]
            let c1 = segment.controlPoints[1]
            var direction = Vector3(c1.x - c0.x, c1.y - c0.y, c1.z - c0.z)
            if direction.lengthSq() > 0 {
                _ = direction.normalize()
            }
            positions.append(contentsOf: [v0.x, v0.y, v0.z, v1.x, v1.y, v1.z])
            for _ in 0..<2 {
                control0.append(contentsOf: [c0.x, c0.y, c0.z])
                control1.append(contentsOf: [c1.x, c1.y, c1.z])
                directions.append(contentsOf: [direction.x, direction.y, direction.z])
            }
        }
        if let currentCode {
            groups.append((currentCode, groupStart, positions.count / 3 - groupStart))
        }
        guard !positions.isEmpty else { return nil }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("control0", Float32BufferAttribute(control0, 3))
        geometry.setAttribute("control1", Float32BufferAttribute(control1, 3))
        geometry.setAttribute("direction", Float32BufferAttribute(directions, 3))
        var objectMaterials: [Material] = []
        for (index, group) in groups.enumerated() where group.count > 0 {
            geometry.addGroup(group.start, group.count, index)
            let source = materialAndEdge(for: group.colorCode, materials: materials).1
            let conditionalMaterial = conditionalLineMaterialType.init()
            conditionalMaterial.color = source.color
            conditionalMaterial.name = source.name
            conditionalMaterial.userData["code"] = group.colorCode
            objectMaterials.append(conditionalMaterial)
        }
        guard !objectMaterials.isEmpty else { return nil }
        let object: LineSegments
        if objectMaterials.count == 1 {
            object = LineSegments(geometry, objectMaterials[0])
        } else {
            object = LineSegments(geometry, objectMaterials)
        }
        object.userData["isConditionalLine"] = true
        return object
    }

    private func computeBuildingSteps(_ group: Group) {
        var stepCount = 0
        func traverse(_ object: Object3D) {
            if object.userData["startingBuildingStep"] as? Bool == true {
                stepCount += 1
            }
            if let childGroup = object as? Group {
                for child in childGroup.children {
                    traverse(child)
                }
            }
            object.userData["buildingStep"] = stepCount
        }
        traverse(group)
        group.userData["numBuildingSteps"] = max(stepCount, 1)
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
                    let error = LoaderError("LDrawLoader: Expected text LDraw data for \"\(url)\".")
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
