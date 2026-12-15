import CoreGraphics
import Foundation

final class LWOForm {
    var props: [String: Any] = [:]

    subscript(key: String) -> Any? {
        get { props[key] }
        set { props[key] = newValue }
    }

    func set(_ key: String, _ value: Any?) {
        if let value { props[key] = value } else { props.removeValue(forKey: key) }
    }

    func form(_ key: String) -> LWOForm {
        if let form = props[key] as? LWOForm { return form }
        let form = LWOForm()
        props[key] = form
        return form
    }

    func forms(_ key: String) -> [LWOForm] {
        props[key] as? [LWOForm] ?? []
    }

    func setForms(_ key: String, _ value: [LWOForm]) {
        props[key] = value
    }

    func append(_ key: String, _ value: Any) {
        var array = props[key] as? [Any] ?? []
        array.append(value)
        props[key] = array
    }

    func appendString(_ key: String, _ value: String) {
        var array = props[key] as? [String] ?? []
        array.append(value)
        props[key] = array
    }

    func appendForm(_ key: String, _ value: LWOForm) {
        var array = props[key] as? [LWOForm] ?? []
        array.append(value)
        props[key] = array
    }

    func dictionary() -> [String: Any] {
        var result: [String: Any] = [:]
        for (key, value) in props {
            result[key] = LWOForm.convert(value)
        }
        return result
    }

    private static func convert(_ value: Any) -> Any {
        if let form = value as? LWOForm {
            return form.dictionary()
        }
        if let forms = value as? [LWOForm] {
            return forms.map { $0.dictionary() }
        }
        if let array = value as? [Any] {
            return array.map { convert($0) }
        }
        return value
    }
}

final class LWOBufferReader {
    private let bytes: [UInt8]
    var offset = 0

    init(_ data: Data) {
        bytes = [UInt8](data)
    }

    func size() -> Int { bytes.count }
    func byteLength() -> Int { bytes.count }
    var endOfFile: Bool { offset >= bytes.count }

    func setOffset(_ newOffset: Int) {
        if newOffset > 0 && newOffset < bytes.count {
            offset = newOffset
        }
    }

    func skip(_ length: Int) {
        offset += length
    }

    private func readByte(_ position: Int) -> UInt8 {
        position >= 0 && position < bytes.count ? bytes[position] : 0
    }

    func getUint8() -> Int {
        let value = Int(readByte(offset))
        offset += 1
        return value
    }

    func getUint16() -> Int {
        let value = (Int(readByte(offset)) << 8) | Int(readByte(offset + 1))
        offset += 2
        return value
    }

    func getInt32() -> Int32 {
        let value = Int32(bitPattern: getUint32())
        return value
    }

    func getUint32() -> UInt32 {
        let value =
            UInt32(readByte(offset)) << 24
            | UInt32(readByte(offset + 1)) << 16
            | UInt32(readByte(offset + 2)) << 8
            | UInt32(readByte(offset + 3))
        offset += 4
        return value
    }

    func getUint64() -> UInt64 {
        let low = UInt64(getUint32())
        let high = UInt64(getUint32())
        return high * 0x1_0000_0000 + low
    }

    func getFloat32() -> CGFloat {
        let value = CGFloat(floatBits: getUint32())
        return value
    }

    func getFloat32Array(_ size: Int) -> [CGFloat] {
        var result: [CGFloat] = []
        result.reserveCapacity(size)
        for _ in 0..<size { result.append(getFloat32()) }
        return result
    }

    func getFloat64() -> Double {
        let high = UInt64(getUint32()) << 32
        let low = UInt64(getUint32())
        return Double(bitPattern: high | low)
    }

    func getFloat64Array(_ size: Int) -> [Double] {
        var result: [Double] = []
        result.reserveCapacity(size)
        for _ in 0..<size { result.append(getFloat64()) }
        return result
    }

    func getVariableLengthIndex() -> Int {
        let firstByte = getUint8()
        if firstByte == 255 {
            return getUint8() * 65536 + getUint8() * 256 + getUint8()
        }
        return firstByte * 256 + getUint8()
    }

    func getIDTag() -> String {
        getString(size: 4)
    }

    func getString() -> String {
        getString(size: nil)
    }

    func getString(size: Int?) -> String {
        if let size, size == 0 { return "" }
        let start = offset
        let length: Int
        if let size {
            length = size
            let end = min(max(start, 0), bytes.count)
            let sliceEnd = min(end + length, bytes.count)
            let result = String(decoding: bytes[end..<sliceEnd], as: UTF8.self)
            offset += length
            return result
        }
        var zeroIndex = start
        while zeroIndex < bytes.count && bytes[zeroIndex] != 0 { zeroIndex += 1 }
        let stringLength = max(0, zeroIndex - start)
        let result = String(decoding: bytes[start..<(start + stringLength)], as: UTF8.self)
        var skipLength = stringLength + 1
        skipLength += skipLength % 2
        offset += skipLength
        return result
    }

    func getStringArray(_ size: Int) -> [String] {
        let value = getString(size: size)
        return value.split(separator: "\0", omittingEmptySubsequences: true).map(String.init)
    }
}

/// Parses LightWave IFF data into a LightWave Object tree.
@MainActor
public final class IFFParser {
    var reader: LWOBufferReader!
    var tree: LWOForm!
    var currentLayer: LWOForm!
    var currentForm: LWOForm!
    var currentNode: LWOForm!
    var currentSurface: LWOForm!
    var parentForm: LWOForm!
    var currentFormEnd = 0
    var currentPoints: [CGFloat] = []

    /// Creates an IFF parser.
    public init() {}

    /// Parses an IFF buffer and returns the resulting LightWave tree.
    public func parse(_ buffer: Data) -> [String: Any] {
        reader = LWOBufferReader(buffer)
        tree = LWOForm()
        tree.set("materials", LWOForm())
        tree.setForms("layers", [])
        tree.setForms("tags", [])
        tree.setForms("textures", [])
        currentLayer = tree
        currentForm = tree
        parseTopForm()
        guard let format = tree["format"] as? String else { return tree.dictionary() }
        if format == "LWO2" {
            while !reader.endOfFile {
                LWO2Parser(self).parseBlock()
            }
        } else if format == "LWO3" {
            while !reader.endOfFile {
                LWO3Parser(self).parseBlock()
            }
        }
        return tree.dictionary()
    }

    func parseTopForm() {
        let topForm = reader.getIDTag()
        if topForm != "FORM" {
            return
        }
        _ = reader.getUint32()
        let type = reader.getIDTag()
        if type == "LWO2" || type == "LWO3" {
            tree.set("format", type)
        }
    }

    func parseForm(_ length: Int) {
        let type = reader.getIDTag()
        switch type {
        case "ISEQ", "ANIM", "STCC", "VPVL", "VPRM", "NROT", "WRPW", "WRPH",
            "FUNC", "FALL", "OPAC", "GRAD", "ENVS", "VMOP", "VMBG",
            "OMAX", "STEX", "CKBG", "CKEY", "VMLA", "VMLB":
            skipForm(length)
        case "META", "NNDS", "NODS", "NDTA", "ADAT", "AOVS", "BLOK",
            "IBGC", "IOPC", "IIMG", "TXTR":
            break
        case "IFAL", "ISCL", "IPOS", "IROT", "IBMP", "IUTD", "IVTD":
            parseTextureNodeAttribute(type)
        case "ENVL":
            parseEnvelope(length)
        case "CLIP":
            if tree["format"] as? String == "LWO2" {
                parseForm(length)
            } else {
                parseClip(length)
            }
        case "STIL":
            parseImage()
        case "XREF":
            reader.skip(8)
            let ref = LWOForm()
            ref.set("index", reader.getUint32())
            ref.set("refName", reader.getString())
            currentForm.set("referenceTexture", ref)
        case "IMST":
            parseImageStateForm()
        case "SURF":
            parseSurfaceForm(length)
        case "VALU":
            parseValueForm()
        case "NTAG":
            parseSubNode(length)
        case "ATTR", "SATR":
            setupForm("attributes", length)
        case "NCON":
            parseConnections(length)
        case "SSHA":
            parentForm = currentForm
            currentForm = currentSurface
            setupForm("surfaceShader", length)
        case "SSHD":
            setupForm("surfaceShaderData", length)
        case "ENTR":
            parseEntryForm(length)
        case "IMAP":
            parseImageMap(length)
        case "TAMP":
            parseXVAL("amplitude", length)
        case "TMAP":
            setupForm("textureMap", length)
        case "CNTR":
            parseXVAL3("center", length)
        case "SIZE":
            parseXVAL3("scale", length)
        case "ROTA":
            parseXVAL3("rotation", length)
        default:
            parseUnknownForm(type, length)
        }
    }

    func setupForm(_ type: String, _ length: Int) {
        if currentForm == nil { currentForm = currentNode }
        currentFormEnd = reader.offset + length
        parentForm = currentForm
        if currentForm[type] == nil {
            let form = LWOForm()
            currentForm.set(type, form)
            currentForm = form
        } else if let form = currentForm[type] as? LWOForm {
            currentForm = form
        }
    }

    func skipForm(_ length: Int) {
        reader.skip(length - 4)
    }

    func parseUnknownForm(_ type: String, _ length: Int) {
        reader.skip(length - 4)
    }

    func parseSurfaceForm(_ length: Int) {
        reader.skip(8)
        let name = reader.getString()
        let surface = LWOForm()
        surface.set("attributes", LWOForm())
        surface.set("connections", LWOForm())
        surface.set("name", name)
        surface.set("inputName", name)
        surface.set("nodes", LWOForm())
        surface.set("source", reader.getString())
        tree.form("materials").set(name, surface)
        currentSurface = surface
        parentForm = tree.form("materials")
        currentForm = surface
        currentFormEnd = reader.offset + length
    }

    func parseSurfaceLwo2(_ length: Int) {
        let name = reader.getString()
        let surface = LWOForm()
        surface.set("attributes", LWOForm())
        surface.set("connections", LWOForm())
        surface.set("name", name)
        surface.set("nodes", LWOForm())
        surface.set("source", reader.getString())
        tree.form("materials").set(name, surface)
        currentSurface = surface
        parentForm = tree.form("materials")
        currentForm = surface
        currentFormEnd = reader.offset + length
    }

    func parseSubNode(_ length: Int) {
        reader.skip(8)
        let name = reader.getString()
        let node = LWOForm()
        node.set("name", name)
        currentForm = node
        currentNode = node
        currentFormEnd = reader.offset + length
    }

    func parseConnections(_ length: Int) {
        currentFormEnd = reader.offset + length
        parentForm = currentForm
        currentForm = currentSurface.form("connections")
    }

    func parseEntryForm(_ length: Int) {
        reader.skip(8)
        let name = reader.getString()
        currentForm = currentNode.form("attributes")
        setupForm(name, length)
    }

    func parseValueForm() {
        reader.skip(8)
        let valueType = reader.getString()
        if valueType == "double" {
            currentForm.set("value", reader.getUint64())
        } else if valueType == "int" {
            currentForm.set("value", reader.getUint32())
        } else if valueType == "vparam" {
            reader.skip(24)
            currentForm.set("value", reader.getFloat64())
        } else if valueType == "vparam3" {
            reader.skip(24)
            currentForm.set("value", reader.getFloat64Array(3))
        }
    }

    func parseImageStateForm() {
        reader.skip(8)
        currentForm.set("mipMapLevel", reader.getFloat32())
    }

    func parseImageMap(_ length: Int) {
        currentFormEnd = reader.offset + length
        parentForm = currentForm
        if currentForm["maps"] == nil { currentForm.set("maps", [LWOForm]()) }
        let map = LWOForm()
        currentForm.appendForm("maps", map)
        currentForm = map
        reader.skip(10)
    }

    func parseTextureNodeAttribute(_ type: String) {
        reader.skip(28)
        reader.skip(20)
        switch type {
        case "ISCL": currentNode.set("scale", reader.getFloat32Array(3))
        case "IPOS": currentNode.set("position", reader.getFloat32Array(3))
        case "IROT": currentNode.set("rotation", reader.getFloat32Array(3))
        case "IFAL": currentNode.set("falloff", reader.getFloat32Array(3))
        case "IBMP": currentNode.set("amplitude", reader.getFloat32())
        case "IUTD": currentNode.set("uTiles", reader.getFloat32())
        case "IVTD": currentNode.set("vTiles", reader.getFloat32())
        default: break
        }
        reader.skip(2)
    }

    func parseEnvelope(_ length: Int) {
        reader.skip(length - 4)
    }

    func parseClip(_ length: Int) {
        let tag = reader.getIDTag()
        if tag == "FORM" {
            reader.skip(16)
            currentNode.set("fileName", reader.getString())
            return
        }
        reader.setOffset(reader.offset - 4)
        currentFormEnd = reader.offset + length
        parentForm = currentForm
        reader.skip(8)
        let texture = LWOForm()
        texture.set("index", reader.getUint32())
        tree.appendForm("textures", texture)
        currentForm = texture
    }

    func parseClipLwo2(_ length: Int) {
        let texture = LWOForm()
        texture.set("index", reader.getUint32())
        texture.set("fileName", "")
        var iterations = 0
        while iterations < 4096 {
            iterations += 1
            let tag = reader.getIDTag()
            let nLength = reader.getUint16()
            if tag == "STIL" {
                texture.set("fileName", reader.getString())
                break
            }
            if nLength >= length { break }
            if reader.endOfFile { break }
        }
        tree.appendForm("textures", texture)
        currentForm = texture
    }

    func parseImage() {
        reader.skip(8)
        currentForm.set("fileName", reader.getString())
    }

    func parseXVAL(_ type: String, _ length: Int) {
        let endOffset = reader.offset + length - 4
        reader.skip(8)
        currentForm.set(type, reader.getFloat32())
        reader.setOffset(endOffset)
    }

    func parseXVAL3(_ type: String, _ length: Int) {
        let endOffset = reader.offset + length - 4
        reader.skip(8)
        let vector = LWOForm()
        vector.set("x", reader.getFloat32())
        vector.set("y", reader.getFloat32())
        vector.set("z", reader.getFloat32())
        currentForm.set(type, vector)
        reader.setOffset(endOffset)
    }

    func parseObjectTag() {
        let tag = reader.getIDTag()
        if tree["objectTags"] == nil { tree.set("objectTags", LWOForm()) }
        let value = LWOForm()
        value.set("tagString", reader.getString())
        tree.form("objectTags").set(tag, value)
    }

    func parseLayer(_ length: Int) {
        let number = reader.getUint16()
        let flags = reader.getUint16()
        let pivot = reader.getFloat32Array(3)
        let layer = LWOForm()
        layer.set("number", number)
        layer.set("flags", flags)
        layer.set("pivot", [-pivot[0], pivot[1], pivot[2]])
        let name = reader.getString()
        layer.set("name", name)
        tree.appendForm("layers", layer)
        currentLayer = layer
        let parsedLength = 16 + stringOffset(name)
        if parsedLength < length {
            layer.set("parent", reader.getUint16())
        } else {
            layer.set("parent", -1)
        }
    }

    func parsePoints(_ length: Int) {
        currentPoints = []
        var index = 0
        while index < length / 4 {
            let x = -reader.getFloat32()
            let y = reader.getFloat32()
            let z = reader.getFloat32()
            currentPoints.append(contentsOf: [x, y, z])
            index += 3
        }
    }

    func parseVertexMapping(_ length: Int, discontinuous: Bool = false) {
        let finalOffset = reader.offset + length
        let channelName = reader.getString()
        if reader.offset == finalOffset {
            currentForm.set("UVChannel", channelName)
            return
        }
        reader.setOffset(reader.offset - stringOffset(channelName))
        let type = reader.getIDTag()
        _ = reader.getUint16()
        let name = reader.getString()
        let remainingLength = length - 6 - stringOffset(name)
        switch type {
        case "TXUV":
            parseUVMapping(name, finalOffset, discontinuous)
        case "MORF", "SPOT":
            parseMorphTargets(name, finalOffset, type)
        case "APSL", "NORM", "WGHT", "MNVW", "PICK", "RGB ", "RGBA":
            reader.skip(remainingLength)
        default:
            reader.skip(remainingLength)
        }
    }

    func parseUVMapping(_ name: String, _ finalOffset: Int, _ discontinuous: Bool) {
        var uvIndices: [Int] = []
        var polyIndices: [Int] = []
        var uvs: [CGFloat] = []
        while reader.offset < finalOffset {
            uvIndices.append(reader.getVariableLengthIndex())
            if discontinuous { polyIndices.append(reader.getVariableLengthIndex()) }
            uvs.append(reader.getFloat32())
            uvs.append(reader.getFloat32())
        }
        if discontinuous {
            if currentLayer["discontinuousUVs"] == nil { currentLayer.set("discontinuousUVs", LWOForm()) }
            let mapping = LWOForm()
            mapping.set("uvIndices", uvIndices)
            mapping.set("polyIndices", polyIndices)
            mapping.set("uvs", uvs)
            currentLayer.form("discontinuousUVs").set(name, mapping)
        } else {
            if currentLayer["uvs"] == nil { currentLayer.set("uvs", LWOForm()) }
            let mapping = LWOForm()
            mapping.set("uvIndices", uvIndices)
            mapping.set("uvs", uvs)
            currentLayer.form("uvs").set(name, mapping)
        }
    }

    func parseMorphTargets(_ name: String, _ finalOffset: Int, _ rawType: String) {
        var indices: [Int] = []
        var points: [CGFloat] = []
        let type = rawType == "MORF" ? "relative" : "absolute"
        while reader.offset < finalOffset {
            indices.append(reader.getVariableLengthIndex())
            points.append(reader.getFloat32())
            points.append(reader.getFloat32())
            points.append(-reader.getFloat32())
        }
        if currentLayer["morphTargets"] == nil { currentLayer.set("morphTargets", LWOForm()) }
        let target = LWOForm()
        target.set("indices", indices)
        target.set("points", points)
        target.set("type", type)
        currentLayer.form("morphTargets").set(name, target)
    }

    func parsePolygonList(_ length: Int) {
        let finalOffset = reader.offset + length
        let rawType = reader.getIDTag()
        var indices: [Int] = []
        var polygonDimensions: [Int] = []
        while reader.offset < finalOffset {
            var numverts = reader.getUint16()
            numverts = numverts & 1023
            polygonDimensions.append(numverts)
            for _ in 0..<numverts {
                indices.append(reader.getVariableLengthIndex())
            }
        }
        var type = rawType
        if polygonDimensions.first == 1 {
            type = "points"
        } else if polygonDimensions.first == 2 {
            type = "lines"
        }
        let geometry = LWOForm()
        geometry.set("type", type)
        geometry.set("vertexIndices", indices)
        geometry.set("polygonDimensions", polygonDimensions)
        geometry.set("points", currentPoints)
        currentLayer.set("geometry", geometry)
    }

    func parseTagStrings(_ length: Int) {
        let tags = reader.getStringArray(length)
        tree.set("tags", tags)
    }

    func parsePolygonTagMapping(_ length: Int) {
        let finalOffset = reader.offset + length
        let type = reader.getIDTag()
        if type == "SURF" {
            parseMaterialIndices(finalOffset)
        } else {
            reader.skip(length - 4)
        }
    }

    func parseMaterialIndices(_ finalOffset: Int) {
        let geometry = currentLayer.form("geometry")
        var values: [Int] = []
        while reader.offset < finalOffset {
            let polygonIndex = reader.getVariableLengthIndex()
            let materialIndex = reader.getUint16()
            values.append(polygonIndex)
            values.append(materialIndex)
        }
        geometry.set("materialIndices", values)
    }

    func parseUnknownCHUNK(_ blockID: String, _ length: Int) {
        currentForm.set(blockID, reader.getString(size: length))
    }
}

private func stringOffset(_ string: String) -> Int {
    let length = string.utf8.count
    return length + 1 + ((length + 1) % 2)
}

@MainActor
final class LWOParserBase {
    let iff: IFFParser
    let isLWO3: Bool

    init(_ parser: IFFParser, isLWO3: Bool) {
        self.iff = parser
        self.isLWO3 = isLWO3
    }

    func parseBlock() {
        let blockID = iff.reader.getIDTag()
        var length = Int(iff.reader.getUint32())
        if !isLWO3 && length > iff.reader.byteLength() - iff.reader.offset {
            iff.reader.offset -= 4
            length = iff.reader.getUint16()
        }
        switch blockID {
        case "FORM":
            iff.parseForm(length)
        case "ICON", "VMPA", "BBOX", "NORM", "PRE ", "POST", "KEY ", "SPAN",
            "TIME", "CLRS", "CLRA", "FILT", "DITH", "CONT", "BRIT", "HUE ", "GAMM", "NEGA",
            "IFLT", "PFLT", "PROJ", "AXIS", "AAST", "PIXB", "STCK",
            "VALU", "PNAM", "INAM", "GRST", "GREN", "GRPT", "FKEY", "IKEY", "CSYS",
            "OPAQ", "CMAP", "NLOC", "NZOM", "NVER", "NSRV", "NCRD", "WRPW", "WRPH",
            "NMOD", "NSEL", "NPRW", "NPLA", "VERS", "ENUM", "TAG ",
            "CGMD", "CGTY", "CGST", "CGEN", "CGTS", "CGTE", "OSMP", "OMDE", "OUTR", "FLAG",
            "TRNL", "SHRP", "RFOP", "RSAN", "TROP", "RBLR", "TBLR", "CLRH", "CLRF", "ADTR",
            "GLOW", "LINE", "ALPH", "VCOL", "ENAB":
            iff.reader.skip(length)
        case "IPIX", "IMIP", "IMOD", "AMOD", "IINV", "INCR", "IAXS", "IFOT", "ITIM",
            "IWRL", "IUTI", "IINX", "IINY", "IINZ", "IREF":
            if length == 4 {
                iff.currentNode.set(blockID, Int(iff.reader.getInt32()))
            } else {
                iff.reader.skip(length)
            }
        case "SURF":
            if isLWO3 {
                iff.parseSurfaceForm(length)
            } else {
                iff.parseSurfaceLwo2(length)
            }
        case "CLIP":
            if isLWO3 {
                iff.parseForm(length)
            } else {
                iff.parseClipLwo2(length)
            }
        case "OTAG":
            iff.parseObjectTag()
        case "LAYR":
            iff.parseLayer(length)
        case "PNTS":
            iff.parsePoints(length)
        case "VMAP":
            iff.parseVertexMapping(length)
        case "AUVU", "AUVN":
            iff.reader.skip(length - 1)
            _ = iff.reader.getVariableLengthIndex()
        case "POLS":
            iff.parsePolygonList(length)
        case "TAGS":
            iff.parseTagStrings(length)
        case "PTAG":
            iff.parsePolygonTagMapping(length)
        case "VMAD":
            iff.parseVertexMapping(length, discontinuous: true)
        case "DESC":
            iff.currentForm.set("description", iff.reader.getString())
        case "TEXT", "CMNT", "NCOM":
            iff.currentForm.set("comment", iff.reader.getString())
        case "NAME":
            iff.currentForm.set("channelName", iff.reader.getString())
        case "WRAP":
            let wrap = LWOForm()
            wrap.set("w", iff.reader.getUint16())
            wrap.set("h", iff.reader.getUint16())
            iff.currentForm.set("wrap", wrap)
        case "IMAG":
            iff.currentForm.set("imageIndex", iff.reader.getVariableLengthIndex())
        case "OREF":
            iff.currentForm.set("referenceObject", iff.reader.getString())
        case "ROID":
            iff.currentForm.set("referenceObjectID", iff.reader.getUint32())
        case "SSHN":
            iff.currentSurface.set("surfaceShaderName", iff.reader.getString())
        case "AOVN":
            iff.currentSurface.set("surfaceCustomAOVName", iff.reader.getString())
        case "NSTA":
            iff.currentForm.set("disabled", iff.reader.getUint16())
        case "NRNM":
            iff.currentForm.set("realName", iff.reader.getString())
        case "NNME":
            let refName = iff.reader.getString()
            iff.currentForm.set("refName", refName)
            iff.currentSurface.form("nodes").set(refName, iff.currentForm)
        case "INME":
            iff.currentForm.appendString("nodeName", iff.reader.getString())
        case "IINN":
            iff.currentForm.appendString("inputNodeName", iff.reader.getString())
        case "IINM":
            iff.currentForm.appendString("inputName", iff.reader.getString())
        case "IONM":
            iff.currentForm.appendString("inputOutputName", iff.reader.getString())
        case "FNAM":
            iff.currentForm.set("fileName", iff.reader.getString())
        case "CHAN":
            if length == 4 {
                iff.currentForm.set("textureChannel", iff.reader.getIDTag())
            } else {
                iff.reader.skip(length)
            }
        case "SMAN":
            let maxSmoothingAngle = iff.reader.getFloat32()
            iff.currentSurface.form("attributes").set("smooth", maxSmoothingAngle >= 0)
        case "COLR":
            let color = LWOForm()
            color.set("value", iff.reader.getFloat32Array(3))
            iff.currentSurface.form("attributes").set("Color", color)
            iff.reader.skip(2)
        case "LUMI":
            let value = LWOForm()
            value.set("value", iff.reader.getFloat32())
            iff.currentSurface.form("attributes").set("Luminosity", value)
            iff.reader.skip(2)
        case "SPEC":
            let value = LWOForm()
            value.set("value", iff.reader.getFloat32())
            iff.currentSurface.form("attributes").set("Specular", value)
            iff.reader.skip(2)
        case "DIFF":
            let value = LWOForm()
            value.set("value", iff.reader.getFloat32())
            iff.currentSurface.form("attributes").set("Diffuse", value)
            iff.reader.skip(2)
        case "REFL":
            let value = LWOForm()
            value.set("value", iff.reader.getFloat32())
            iff.currentSurface.form("attributes").set("Reflection", value)
            iff.reader.skip(2)
        case "GLOS":
            let value = LWOForm()
            value.set("value", iff.reader.getFloat32())
            iff.currentSurface.form("attributes").set("Glossiness", value)
            iff.reader.skip(2)
        case "TRAN":
            iff.currentSurface.form("attributes").set("opacity", iff.reader.getFloat32())
            iff.reader.skip(2)
        case "BUMP":
            iff.currentSurface.form("attributes").set("bumpStrength", iff.reader.getFloat32())
            iff.reader.skip(2)
        case "SIDE":
            iff.currentSurface.form("attributes").set("side", iff.reader.getUint16())
        case "RIMG":
            iff.currentSurface.form("attributes").set("reflectionMap", iff.reader.getVariableLengthIndex())
        case "RIND":
            iff.currentSurface.form("attributes").set("refractiveIndex", iff.reader.getFloat32())
            iff.reader.skip(2)
        case "TIMG":
            iff.currentSurface.form("attributes").set("refractionMap", iff.reader.getVariableLengthIndex())
        case "IMAP":
            if isLWO3 {
                iff.currentSurface.form("attributes").set("imageMapIndex", iff.reader.getUint32())
            } else {
                iff.reader.skip(2)
            }
        case "TMAP":
            iff.reader.skip(length)
        case "IUVI":
            iff.currentNode.set("UVChannel", iff.reader.getString(size: length))
        case "IUTL":
            iff.currentNode.set("widthWrappingMode", iff.reader.getUint32())
        case "IVTL":
            iff.currentNode.set("heightWrappingMode", iff.reader.getUint32())
        case "BLOK":
            break
        default:
            iff.parseUnknownCHUNK(blockID, length)
        }
        if iff.reader.offset >= iff.currentFormEnd {
            iff.currentForm = iff.parentForm
        }
    }
}

/// Parses LWO2 block chunks for an ``IFFParser``.
@MainActor
public struct LWO2Parser {
    private let iff: IFFParser

    /// Creates an LWO2 block parser.
    public init(_ parser: IFFParser) {
        self.iff = parser
    }

    /// Parses one block at the current reader offset.
    public func parseBlock() {
        LWOParserBase(iff, isLWO3: false).parseBlock()
    }
}

/// Parses LWO3 block chunks for an ``IFFParser``.
@MainActor
public struct LWO3Parser {
    private let iff: IFFParser

    /// Creates an LWO3 block parser.
    public init(_ parser: IFFParser) {
        self.iff = parser
    }

    /// Parses one block at the current reader offset.
    public func parseBlock() {
        LWOParserBase(iff, isLWO3: true).parseBlock()
    }
}
