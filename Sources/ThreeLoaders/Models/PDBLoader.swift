import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath

@ThreeMemberwiseInit

/// Parsed atoms, bonds, and geometries for a PDB file.
@MainActor
public struct PDBLoaderResult {
    /// Atom point positions and colors.
    public var geometryAtoms: BufferGeometry
    /// Bond line positions.
    public var geometryBonds: BufferGeometry
    /// Raw atom records as `[x, y, z, [r, g, b], elementName]`.
    public var atoms: [[Any]]
}

/// A loader for Protein Data Bank (PDB) molecular files.
///
/// ```js
/// const loader = new PDBLoader();
/// const result = await loader.loadAsync( 'models/pdb/caffeine.pdb' );
/// ```
///
/// ```swift
/// let loader = PDBLoader()
/// let result = try await loader.loadAsync("models/pdb/caffeine.pdb") as! PDBLoaderResult
/// ```
@MainActor
open class PDBLoader: Loader {
    private static let cpk: [String: [Int]] = [
        "h": [255, 255, 255], "he": [217, 255, 255], "li": [204, 128, 255], "be": [194, 255, 0], "b": [255, 181, 181],
        "c": [144, 144, 144], "n": [48, 80, 248], "o": [255, 13, 13], "f": [144, 224, 80], "ne": [179, 227, 245],
        "na": [171, 92, 242], "mg": [138, 255, 0], "al": [191, 166, 166], "si": [240, 200, 160], "p": [255, 128, 0],
        "s": [255, 255, 48], "cl": [31, 240, 31], "ar": [128, 209, 227], "k": [143, 64, 212], "ca": [61, 255, 0],
        "sc": [230, 230, 230], "ti": [191, 194, 199], "v": [166, 166, 171], "cr": [138, 153, 199],
        "mn": [156, 122, 199], "fe": [224, 102, 51], "co": [240, 144, 160], "ni": [80, 208, 80], "cu": [200, 128, 51],
        "zn": [125, 128, 176], "ga": [194, 143, 143], "ge": [102, 143, 143], "as": [189, 128, 227],
        "se": [255, 161, 0], "br": [166, 41, 41], "kr": [92, 184, 209], "rb": [112, 46, 176], "sr": [0, 255, 0],
        "y": [148, 255, 255], "zr": [148, 224, 224], "nb": [115, 194, 201], "mo": [84, 181, 181], "tc": [59, 158, 158],
        "ru": [36, 143, 143], "rh": [10, 125, 140], "pd": [0, 105, 133], "ag": [192, 192, 192], "cd": [255, 217, 143],
        "in": [166, 117, 115], "sn": [102, 128, 128], "sb": [158, 99, 181], "te": [212, 122, 0], "i": [148, 0, 148],
        "xe": [66, 158, 176], "cs": [87, 23, 143], "ba": [0, 201, 0], "la": [112, 212, 255], "ce": [255, 255, 199],
        "pr": [217, 255, 199], "nd": [199, 255, 199], "pm": [163, 255, 199], "sm": [143, 255, 199],
        "eu": [97, 255, 199], "gd": [69, 255, 199], "tb": [48, 255, 199], "dy": [31, 255, 199], "ho": [0, 255, 156],
        "er": [0, 230, 117], "tm": [0, 212, 82], "yb": [0, 191, 56], "lu": [0, 171, 36], "hf": [77, 194, 255],
        "ta": [77, 166, 255], "w": [33, 148, 214], "re": [38, 125, 171], "os": [38, 102, 150], "ir": [23, 84, 135],
        "pt": [208, 208, 224], "au": [255, 209, 35], "hg": [184, 184, 208], "tl": [166, 84, 77], "pb": [87, 89, 97],
        "bi": [158, 79, 181], "po": [171, 92, 0], "at": [117, 79, 69], "rn": [66, 130, 150], "fr": [66, 0, 102],
        "ra": [0, 125, 0], "ac": [112, 171, 250], "th": [0, 186, 255], "pa": [0, 161, 255], "u": [0, 143, 255],
        "np": [0, 128, 255], "pu": [0, 107, 255], "am": [84, 92, 242], "cm": [120, 92, 227], "bk": [138, 79, 227],
        "cf": [161, 54, 212], "es": [179, 31, 212], "fm": [179, 31, 186], "md": [179, 13, 166], "no": [189, 13, 135],
        "lr": [199, 0, 102], "rf": [204, 0, 89], "db": [209, 0, 79], "sg": [217, 0, 69], "bh": [224, 0, 56],
        "hs": [230, 0, 46], "mt": [235, 0, 38], "ds": [235, 0, 38], "rg": [235, 0, 38], "cn": [235, 0, 38],
        "uut": [235, 0, 38], "uuq": [235, 0, 38], "uup": [235, 0, 38], "uuh": [235, 0, 38], "uus": [235, 0, 38],
        "uuo": [235, 0, 38],
    ]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads a PDB file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((PDBLoaderResult) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { result in callback(result) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a PDB file asynchronously.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: PDBLoaderResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { value in
                    result = value
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("PDBLoader: No molecule was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses PDB text into atom and bond geometries.
    public func parse(_ text: String) -> PDBLoaderResult {
        var atoms: [[Any]] = []
        var bonds: [[Int]] = []
        var bondHash: [String: Int] = [:]
        var atomMap: [Int: [Any]] = [:]
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)

        func trim(_ value: String) -> String {
            value.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        func field(_ line: String, _ start: Int, _ end: Int) -> String {
            let chars = Array(line)
            guard start < chars.count else { return "" }
            return String(chars[start..<min(end, chars.count)])
        }
        func bondHashKey(_ s: Int, _ e: Int) -> String {
            "s\(min(s, e))e\(max(s, e))"
        }
        func parseBond(_ start: Int, _ length: Int, _ satom: Int, _ line: String) {
            let text = field(line, start, start + length).trimmingCharacters(in: .whitespaces)
            guard let eatom = Int(text), eatom != 0 else { return }
            let key = bondHashKey(satom, eatom)
            if bondHash[key] == nil {
                bonds.append([satom - 1, eatom - 1, 1])
                bondHash[key] = bonds.count - 1
            }
        }

        for line in lines {
            if line.hasPrefix("ATOM") || line.hasPrefix("HETATM") {
                let x = CGFloat(field(line, 30, 38).trimmingCharacters(in: .whitespaces)) ?? 0
                let y = CGFloat(field(line, 38, 46).trimmingCharacters(in: .whitespaces)) ?? 0
                let z = CGFloat(field(line, 46, 54).trimmingCharacters(in: .whitespaces)) ?? 0
                let index = (Int(field(line, 6, 11).trimmingCharacters(in: .whitespaces)) ?? 1) - 1
                var element = trim(field(line, 76, 78)).lowercased()
                if element.isEmpty {
                    element = trim(field(line, 12, 14)).lowercased()
                }
                let cpk = Self.cpk[element] ?? [255, 255, 255]
                let name = element.isEmpty ? "" : element.prefix(1).uppercased() + element.dropFirst()
                let atomData: [Any] = [x, y, z, cpk, name]
                atoms.append(atomData)
                atomMap[index] = atomData
            } else if line.hasPrefix("CONECT") {
                let satom = Int(field(line, 6, 11).trimmingCharacters(in: .whitespaces)) ?? 0
                parseBond(11, 5, satom, line)
                parseBond(16, 5, satom, line)
                parseBond(21, 5, satom, line)
                parseBond(26, 5, satom, line)
            }
        }

        let geometryAtoms = BufferGeometry()
        let geometryBonds = BufferGeometry()
        var verticesAtoms: [CGFloat] = []
        var colorsAtoms: [CGFloat] = []
        var verticesBonds: [CGFloat] = []
        var color = Color()
        for atom in atoms {
            let x = atom[0] as? CGFloat ?? 0
            let y = atom[1] as? CGFloat ?? 0
            let z = atom[2] as? CGFloat ?? 0
            let cpk = atom[3] as? [Int] ?? [255, 255, 255]
            verticesAtoms.append(contentsOf: [x, y, z])
            color.setRGB(CGFloat(cpk[0]) / 255, CGFloat(cpk[1]) / 255, CGFloat(cpk[2]) / 255, SRGBColorSpace)
            colorsAtoms.append(contentsOf: [color.r, color.g, color.b])
        }
        for bond in bonds {
            guard let startAtom = atomMap[bond[0]], let endAtom = atomMap[bond[1]] else { continue }
            verticesBonds.append(contentsOf: [
                startAtom[0] as? CGFloat ?? 0, startAtom[1] as? CGFloat ?? 0, startAtom[2] as? CGFloat ?? 0,
                endAtom[0] as? CGFloat ?? 0, endAtom[1] as? CGFloat ?? 0, endAtom[2] as? CGFloat ?? 0,
            ])
        }
        geometryAtoms.setAttribute("position", Float32BufferAttribute(verticesAtoms, 3))
        geometryAtoms.setAttribute("color", Float32BufferAttribute(colorsAtoms, 3))
        geometryBonds.setAttribute("position", Float32BufferAttribute(verticesBonds, 3))
        return PDBLoaderResult(geometryAtoms: geometryAtoms, geometryBonds: geometryBonds, atoms: atoms)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((PDBLoaderResult) -> Void)?,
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
                    let error = LoaderError("PDBLoader: Expected text data for \"\(url)\".")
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
}
