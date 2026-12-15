import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let meshUUID = "4ED7D4E4-E947-11D3-BFE5-0010830122F0"
private let pointUUID = "C3101A1D-F157-11D3-BFE7-0010830122F0"
private let pointCloudUUID = "2488F347-F8FA-11D3-BFEC-0010830122F0"
private let lineCurveUUID = "4ED7D4DB-E947-11D3-BFE5-0010830122F0"
private let polylineCurveUUID = "4ED7D4E6-E947-11D3-BFE5-0010830122F0"
private let nurbsCurveUUID = "4ED7D4DD-E947-11D3-BFE5-0010830122F0"
private let arcCurveUUID = "CF33BE2A-09B4-11D4-BFFB-0010830122F0"
private let lightUUID = "85A08513-F383-11D3-BFE7-0010830122F0"
private let layerUUID = "95809813-E985-11D3-BFE5-0010830122F0"
private let materialUUID = "60B5DBBC-E660-11D3-BFE4-0010830122F0"
private let instanceRefUUID = "F9CFB638-B9D4-4340-87E3-C56E7865D96A"
private let instanceDefUUID = "26F8BFF6-2618-417F-A158-153D64A94989"
private let textDotUUID = "74198302-CDF4-4F95-9609-6D684F22AB37"
private let pbrUUID = "5694E1AC-40E6-44F4-9CA9-3B6D0E8C4440"
private let nilUUID = "00000000-0000-0000-0000-000000000000"

private func le16(_ value: UInt16) -> [UInt8] {
    [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)]
}

private func le32(_ value: UInt32) -> [UInt8] {
    [
        UInt8(value & 0xFF),
        UInt8((value >> 8) & 0xFF),
        UInt8((value >> 16) & 0xFF),
        UInt8((value >> 24) & 0xFF),
    ]
}

private func le64(_ value: UInt64) -> [UInt8] {
    le32(UInt32(value & 0xFFFF_FFFF)) + le32(UInt32(value >> 32))
}

private func int32(_ value: Int) -> [UInt8] {
    le32(UInt32(bitPattern: Int32(value)))
}

private func int64(_ value: Int) -> [UInt8] {
    le64(UInt64(bitPattern: Int64(value)))
}

private func float64(_ value: Double) -> [UInt8] {
    le64(value.bitPattern)
}

private func float32(_ value: CGFloat) -> [UInt8] {
    le32(value.floatBitPattern)
}

private func doubles(_ values: [Double]) -> [UInt8] {
    values.flatMap { float64($0) }
}

private func floats(_ values: [CGFloat]) -> [UInt8] {
    values.flatMap { float32($0) }
}

private func text(_ value: String) -> [UInt8] {
    let units = Array(value.utf16)
    var bytes = int32(units.count + 1)
    for unit in units {
        bytes += le16(unit)
    }
    bytes += [0, 0]
    return bytes
}

private func uuidBytes(_ value: String) -> [UInt8] {
    let hex = value.replacingOccurrences(of: "-", with: "")
    var raw: [UInt8] = []
    var index = hex.startIndex
    while index < hex.endIndex {
        let next = hex.index(index, offsetBy: 2)
        raw.append(UInt8(hex[index..<next], radix: 16) ?? 0)
        index = next
    }
    return [raw[3], raw[2], raw[1], raw[0], raw[5], raw[4], raw[7], raw[6]] + raw[8..<16]
}

private func colorRef(_ r: UInt8, _ g: UInt8, _ b: UInt8) -> UInt32 {
    UInt32(r) | (UInt32(g) << 8) | (UInt32(b) << 16)
}

private func longChunk(_ typecode: UInt32, _ body: [UInt8]) -> [UInt8] {
    var content = body
    if typecode & 0x8000 != 0 {
        content += [0, 0, 0, 0]
    }
    return le32(typecode) + int64(content.count) + content
}

private func shortChunk(_ typecode: UInt32, _ value: Int = 0) -> [UInt8] {
    le32(typecode) + int64(value)
}

private func anonymousChunk(major: Int, minor: Int, _ body: [UInt8]) -> [UInt8] {
    longChunk(0x4000_8000, int32(major) + int32(minor) + body)
}

private func classChunk(uuid: String, data: [UInt8], userDatas: [[UInt8]] = []) -> [UInt8] {
    var body = longChunk(0x0002_FFFB, uuidBytes(uuid))
    body += longChunk(0x0002_FFFC, data)
    for userData in userDatas {
        body += userData
    }
    body += shortChunk(0x8200_7FFF)
    return longChunk(0x0002_7FFA, body)
}

private func tableChunk(_ typecode: UInt32, records: [[UInt8]]) -> [UInt8] {
    var body: [UInt8] = []
    for record in records {
        body += record
    }
    body += shortChunk(0xFFFF_FFFF)
    return longChunk(typecode, body)
}

private func attributesData(
    id: String,
    layerIndex: Int = 0,
    name: String = "",
    materialIndex: Int? = nil,
    materialSource: Int = 0,
    colorSource: Int = 0,
    objectColor: UInt32 = 0,
    castsShadows: Bool = true,
    receivesShadows: Bool = true,
) -> [UInt8] {
    var body: [UInt8] = [0x21]
    body += uuidBytes(id)
    body += int32(layerIndex)
    if !name.isEmpty {
        body += [1] + text(name)
    }
    if let materialIndex {
        body += [4] + int32(materialIndex)
    }
    let rendering =
        int32(1) + int32(3) + int32(0) + int32(0)
        + [castsShadows ? 1 : 0, receivesShadows ? 1 : 0, 0]
    body += [5] + longChunk(0x4000_8000, rendering)
    if colorSource == 1 {
        body += [6] + le32(objectColor)
    }
    if colorSource != 0 {
        body += [13, UInt8(colorSource)]
    }
    if materialSource != 0 {
        body += [16, UInt8(materialSource)]
    }
    body += [0]
    return body
}

private func layerData(
    index: Int,
    name: String,
    color: UInt32,
    visible: Bool,
    locked: Bool = false,
    renderMaterialIndex: Int,
    id: String,
) -> [UInt8] {
    var body: [UInt8] = [0x16]
    body += int32(locked ? 2 : 0)
    body += int32(index)
    body += int32(0)
    body += int32(renderMaterialIndex)
    body += int32(0)
    body += le32(color)
    body += [UInt8](repeating: 0, count: 20)
    body += text(name)
    body += [visible ? 1 : 0]
    body += int32(0)
    body += le32(0)
    body += float64(0)
    body += [locked ? 1 : 0]
    body += uuidBytes(id)
    body += uuidBytes(nilUUID)
    body += [1]
    return body
}

private func materialV5Data(
    id: String,
    name: String,
    diffuse: UInt32,
    transparency: Double,
    reflectivity: Double,
    ior: Double,
    disableLighting: Bool,
    userDatas: [[UInt8]] = [],
) -> (data: [UInt8], userDatas: [[UInt8]]) {
    var body: [UInt8] = []
    body += uuidBytes(id)
    body += int32(0)
    body += text(name)
    body += uuidBytes("99999999-9999-9999-9999-999999999999")
    body += le32(colorRef(127, 127, 127))
    body += le32(diffuse)
    body += le32(0)
    body += le32(colorRef(255, 255, 255))
    body += le32(0)
    body += le32(colorRef(255, 255, 255))
    body += float64(ior) + float64(reflectivity) + float64(0) + float64(transparency)
    body += anonymousChunk(major: 1, minor: 0, int32(0))
    body += text("")
    body += int32(0)
    body += [0]
    body += [disableLighting ? 1 : 0]
    body += [0]
    body += float64(0) + float64(0) + float64(0)
    body += uuidBytes(nilUUID)
    body += [0]
    return ([0x20] + anonymousChunk(major: 1, minor: 6, body), userDatas)
}

private func pbrUserData(
    baseColor: (CGFloat, CGFloat, CGFloat),
    metallic: Double,
    roughness: Double,
    opacity: Double,
) -> [UInt8] {
    var parameters: [UInt8] = []
    parameters += float32(baseColor.0) + float32(baseColor.1) + float32(baseColor.2) + float32(1)
    parameters += int32(0)
    parameters += float64(0)
    parameters += float32(1) + float32(1) + float32(1) + float32(1)
    parameters += float64(0)
    let solids: [Double] = [
        metallic, 0.5, 0, roughness, 0, 0, 0, 0, 0, 0, 1.5, opacity, 0,
    ]
    parameters += doubles(solids)
    parameters += float32(0) + float32(0) + float32(0) + float32(0)
    parameters += float64(1)
    let payload = anonymousChunk(major: 1, minor: 2, parameters)
    var header = uuidBytes(pbrUUID)
    header += uuidBytes("11111111-1111-1111-1111-111111111111")
    header += int32(1)
    header += [UInt8](repeating: 0, count: 128)
    header += uuidBytes(nilUUID)
    header += [0]
    header += int32(5) + int32(200_910_190)
    return longChunk(0x0002_7FFD, [0x21] + longChunk(0x0002_FFF9, header) + payload)
}

private func meshHeader(vcount: Int, fcount: Int, faceIndices: [UInt8]) -> [UInt8] {
    var body: [UInt8] = [0x32]
    body += int32(vcount)
    body += int32(fcount)
    body += doubles([Double](repeating: 0, count: 8))
    body += float64(1) + float64(1)
    body += floats([CGFloat](repeating: 0, count: 6))
    body += floats([CGFloat](repeating: 0, count: 6))
    body += floats([CGFloat](repeating: 0, count: 4))
    body += int32(0)
    body += [0]
    body += [0, 0, 0, 0]
    body += int32(vcount < 256 ? 1 : 2)
    body += faceIndices
    return body
}

private func rawFloatBuffer(_ values: [CGFloat]) -> [UInt8] {
    let raw = floats(values)
    return le32(UInt32(raw.count)) + le32(0) + [0] + raw
}

private func rawColorBuffer(_ colors: [UInt32]) -> [UInt8] {
    var raw: [UInt8] = []
    for color in colors {
        raw += le32(color)
    }
    return le32(UInt32(raw.count)) + le32(0) + [0] + raw
}

private func compressedFloatBuffer(_ base64: String, uncompressedSize: Int) -> [UInt8] {
    let compressed = [UInt8](Data(base64Encoded: base64)!)
    return le32(UInt32(uncompressedSize)) + le32(0) + [1] + longChunk(0x4000_8000, compressed)
}

private func meshData(
    vertices: [CGFloat],
    normals: [CGFloat],
    uvs: [CGFloat],
    colors: [UInt32],
    faceIndices: [UInt8],
) -> [UInt8] {
    var body = meshHeader(
        vcount: vertices.count / 3,
        fcount: faceIndices.count / 4,
        faceIndices: faceIndices,
    )
    body += rawFloatBuffer(vertices)
    body += rawFloatBuffer(normals)
    body += rawFloatBuffer(uvs)
    body += le32(0)
    body += rawColorBuffer(colors)
    body += int32(0)
    return body
}

private func compressedMeshData() -> [UInt8] {
    var body = meshHeader(vcount: 3, fcount: 1, faceIndices: [0, 1, 2, 2])
    body += compressedFloatBuffer("eJxjYEAGDfYMWPgAFIoBfw==", uncompressedSize: 36)
    body += compressedFloatBuffer("eJxjYICBBnsGHGwAHr0CPg==", uncompressedSize: 36)
    body += compressedFloatBuffer("eJxjYICBBnsGJDYAC4oBfw==", uncompressedSize: 24)
    body += le32(0)
    let compressedColors = [UInt8](Data(base64Encoded: "eJz7z8DwHwwZ/v8HACPoBfs=")!)
    body += le32(12) + le32(0) + [1] + longChunk(0x4000_8000, compressedColors)
    body += int32(0)
    return body
}

private func pointData(x: Double, y: Double, z: Double) -> [UInt8] {
    [0x10] + float64(x) + float64(y) + float64(z)
}

private func lineCurveData(_ from: (Double, Double, Double), _ to: (Double, Double, Double)) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += float64(from.0) + float64(from.1) + float64(from.2)
    body += float64(to.0) + float64(to.1) + float64(to.2)
    body += float64(0) + float64(1) + int32(3)
    return body
}

private func polylineCurveData(_ points: [(Double, Double, Double)]) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += int32(points.count)
    for point in points {
        body += float64(point.0) + float64(point.1) + float64(point.2)
    }
    body += int32(points.count)
    for index in 0..<points.count {
        body += float64(Double(index))
    }
    body += int32(3)
    return body
}

private func nurbsCurveData(
    order: Int,
    knots: [Double],
    cvs: [(Double, Double, Double)],
) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += int32(3)
    body += int32(0)
    body += int32(order)
    body += int32(cvs.count)
    body += int32(0) + int32(0)
    body += doubles([Double](repeating: 0, count: 6))
    body += int32(knots.count)
    body += doubles(knots)
    body += int32(cvs.count)
    for cv in cvs {
        body += float64(cv.0) + float64(cv.1) + float64(cv.2)
    }
    return body
}

private func arcCurveData(
    center: (Double, Double, Double),
    radius: Double,
    startAngle: Double,
    endAngle: Double,
) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += doubles([
        center.0, center.1, center.2,
        1, 0, 0,
        0, 1, 0,
        0, 0, 1,
        0, 0, 0, -0.0,
    ])
    body += float64(radius)
    body += doubles([Double](repeating: 0, count: 9))
    body += float64(startAngle) + float64(endAngle)
    body += float64(0) + float64(1)
    body += int32(3)
    return body
}

private func pointCloudData() -> [UInt8] {
    var body: [UInt8] = [0x11]
    body += int32(2)
    body += doubles([0, 0, 0, 1, 1, 1])
    body += doubles([Double](repeating: 0, count: 16))
    body += doubles([Double](repeating: 0, count: 6))
    body += int32(0)
    body += int32(2)
    body += doubles([0, 0, 1, 0, 0, 1])
    body += int32(2)
    body += le32(colorRef(0, 255, 0)) + le32(colorRef(0, 0, 255))
    return body
}

private func textDotData(
    point: (Double, Double, Double),
    height: Int,
    label: String,
    fontFace: String,
) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += float64(point.0) + float64(point.1) + float64(point.2)
    body += int32(height)
    body += text(label)
    body += text(fontFace)
    return body
}

private func lightData(
    style: Int,
    intensity: Double,
    diffuse: UInt32,
    location: (Double, Double, Double),
    direction: (Double, Double, Double),
    spotAngle: Double = 30,
) -> [UInt8] {
    var body: [UInt8] = [0x12]
    body += int32(1)
    body += int32(style)
    body += float64(intensity)
    body += float64(0)
    body += le32(0)
    body += le32(diffuse)
    body += le32(0)
    body += float64(direction.0) + float64(direction.1) + float64(direction.2)
    body += float64(location.0) + float64(location.1) + float64(location.2)
    body += float64(spotAngle)
    body += float64(0)
    body += float64(0) + float64(0) + float64(0)
    body += float64(1)
    body += int32(0)
    body += uuidBytes("22222222-2222-2222-2222-222222222222")
    body += text("Light")
    body += float64(0) + float64(0) + float64(0)
    body += float64(0) + float64(0) + float64(0)
    body += float64(0.5)
    return body
}

private func instanceDefinitionData(
    id: String,
    name: String,
    objectIds: [String],
) -> [UInt8] {
    var body: [UInt8] = [0x16]
    body += uuidBytes(id)
    body += int32(objectIds.count)
    for objectId in objectIds {
        body += uuidBytes(objectId)
    }
    body += text(name)
    body += text("")
    body += text("")
    body += text("")
    body += doubles([Double](repeating: 0, count: 6))
    body += int32(0)
    body += text("")
    return body
}

private func instanceReferenceData(
    parentId: String,
    translation: (Double, Double, Double),
) -> [UInt8] {
    var body: [UInt8] = [0x10]
    body += uuidBytes(parentId)
    body += doubles([
        1, 0, 0, translation.0,
        0, 1, 0, translation.1,
        0, 0, 1, translation.2,
        0, 0, 0, 1,
    ])
    body += doubles([Double](repeating: 0, count: 6))
    return body
}

private func objectRecord(
    typeCode: Int,
    uuid: String,
    data: [UInt8],
    attributes: [UInt8]?,
) -> [UInt8] {
    var body = shortChunk(0x8200_0071, typeCode)
    body += classChunk(uuid: uuid, data: data)
    if let attributes {
        body += longChunk(0x0200_8072, attributes)
    }
    body += shortChunk(0x8200_007F)
    return longChunk(0x2000_8070, body)
}

private func lightRecord(
    data: [UInt8],
    attributes: [UInt8],
) -> [UInt8] {
    var body = classChunk(uuid: lightUUID, data: data)
    body += longChunk(0x0200_8061, attributes)
    body += shortChunk(0x8200_006F)
    return longChunk(0x2000_8060, body)
}

private func materialRecord(_ data: [UInt8], userDatas: [[UInt8]]) -> [UInt8] {
    longChunk(0x2000_8040, classChunk(uuid: materialUUID, data: data, userDatas: userDatas))
}

private func layerRecord(_ data: [UInt8]) -> [UInt8] {
    longChunk(0x2000_8050, classChunk(uuid: layerUUID, data: data))
}

private func instanceDefinitionRecord(_ data: [UInt8]) -> [UInt8] {
    longChunk(0x2000_8076, classChunk(uuid: instanceDefUUID, data: data))
}

private func startChunk() -> [UInt8] {
    let comment = Array("Rhino fixture".utf8)
    return longChunk(0x0000_0001, comment)
}

private func propertiesTable(_ opennurbsVersion: UInt32) -> [UInt8] {
    longChunk(
        0x1000_0014,
        shortChunk(0xA000_0026, Int(opennurbsVersion)) + shortChunk(0xFFFF_FFFF),
    )
}

private func settingsTable(unitSystem: Int, metersPerUnit: Double, currentLayer: Int) -> [UInt8] {
    var units = int32(102)
    units += int32(unitSystem)
    units += float64(0.001) + float64(0.0174532925199433) + float64(1e-6)
    units += int32(0) + int32(3)
    units += float64(metersPerUnit)
    units += text("")
    var body = longChunk(0x2000_8031, units)
    body += shortChunk(0xA000_0038, currentLayer)
    body += shortChunk(0xFFFF_FFFF)
    return longChunk(0x1000_0015, body)
}

private func sceneFixture(opennurbsVersion: UInt32 = 200_910_190) -> Data {
    let layer0 = "10000000-0000-0000-0000-000000000001"
    let layer1 = "10000000-0000-0000-0000-000000000002"
    let paint = "20000000-0000-0000-0000-000000000001"
    let steel = "20000000-0000-0000-0000-000000000002"
    let blockId = "30000000-0000-0000-0000-000000000001"
    let blockObjectId = "40000000-0000-0000-0000-000000000001"
    let referenceId = "40000000-0000-0000-0000-000000000002"

    var file = Array("3D Geometry File Format 70      ".utf8)
    file += startChunk()
    file += propertiesTable(opennurbsVersion)
    file += settingsTable(unitSystem: 2, metersPerUnit: 0.001, currentLayer: 0)
    file += longChunk(0x1000_0016, shortChunk(0xFFFF_FFFF))

    let paintMaterial = materialV5Data(
        id: paint,
        name: "Paint",
        diffuse: colorRef(0x33, 0x66, 0x99),
        transparency: 0.25,
        reflectivity: 0.6,
        ior: 1.4,
        disableLighting: true,
        userDatas: [pbrUserData(baseColor: (0.2, 0.4, 0.6), metallic: 0.8, roughness: 0.3, opacity: 0.9)],
    )
    let steelMaterial = materialV5Data(
        id: steel,
        name: "Steel",
        diffuse: colorRef(128, 128, 128),
        transparency: 0,
        reflectivity: 0.1,
        ior: 1.5,
        disableLighting: false,
    )
    file += tableChunk(
        0x1000_0010,
        records: [
            materialRecord(paintMaterial.data, userDatas: paintMaterial.userDatas),
            materialRecord(steelMaterial.data, userDatas: steelMaterial.userDatas),
        ],
    )
    file += tableChunk(
        0x1000_0011,
        records: [
            layerRecord(
                layerData(
                    index: 0,
                    name: "Default",
                    color: colorRef(255, 0, 0),
                    visible: true,
                    renderMaterialIndex: 0,
                    id: layer0,
                )
            ),
            layerRecord(
                layerData(
                    index: 1,
                    name: "Hidden",
                    color: colorRef(0, 255, 0),
                    visible: false,
                    renderMaterialIndex: -1,
                    id: layer1,
                )
            ),
        ],
    )
    file += tableChunk(
        0x1000_0012,
        records: [
            lightRecord(
                data: lightData(
                    style: 8,
                    intensity: 0.75,
                    diffuse: colorRef(255, 200, 100),
                    location: (1, 2, 3),
                    direction: (0, 0, 0),
                ),
                attributes: attributesData(
                    id: "50000000-0000-0000-0000-000000000001",
                    name: "Point",
                    castsShadows: false,
                ),
            ),
            lightRecord(
                data: lightData(
                    style: 7,
                    intensity: 0.5,
                    diffuse: colorRef(100, 150, 255),
                    location: (0, 10, 0),
                    direction: (1, 0, 0),
                ),
                attributes: attributesData(
                    id: "50000000-0000-0000-0000-000000000002",
                    name: "Sun",
                ),
            ),
            lightRecord(
                data: lightData(
                    style: 11,
                    intensity: 1,
                    diffuse: colorRef(255, 255, 255),
                    location: (0, 0, 0),
                    direction: (1, 0, 0),
                ),
                attributes: attributesData(
                    id: "50000000-0000-0000-0000-000000000003",
                    name: "Linear",
                ),
            ),
        ],
    )
    file += tableChunk(
        0x1000_0021,
        records: [
            instanceDefinitionRecord(
                instanceDefinitionData(
                    id: blockId,
                    name: "Block",
                    objectIds: [blockObjectId],
                )
            )
        ],
    )

    let quad = meshData(
        vertices: [0, 0, 0, 2, 0, 0, 2, 2, 0, 0, 2, 0],
        normals: [0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1],
        uvs: [0, 0, 1, 0, 1, 1, 0, 1],
        colors: [
            colorRef(255, 0, 0),
            colorRef(0, 255, 0),
            colorRef(0, 0, 255),
            colorRef(255, 255, 255),
        ],
        faceIndices: [0, 1, 2, 3],
    )
    let objects: [[UInt8]] = [
        objectRecord(
            typeCode: 0x20,
            uuid: meshUUID,
            data: quad,
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000001",
                layerIndex: 0,
                name: "Quad",
                materialSource: 0,
                colorSource: 0,
                castsShadows: false,
                receivesShadows: true,
            ),
        ),
        objectRecord(
            typeCode: 0x20,
            uuid: meshUUID,
            data: compressedMeshData(),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000002",
                layerIndex: 0,
                name: "Box",
                materialIndex: 1,
                materialSource: 1,
                colorSource: 0,
            ),
        ),
        objectRecord(
            typeCode: 1,
            uuid: pointUUID,
            data: pointData(x: 3, y: 4, z: 5),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000003",
                layerIndex: 1,
                name: "Dot",
                materialIndex: 1,
                materialSource: 1,
                colorSource: 1,
                objectColor: colorRef(0, 255, 0),
            ),
        ),
        objectRecord(
            typeCode: 4,
            uuid: polylineCurveUUID,
            data: polylineCurveData([(0, 0, 0), (1, 0, 0), (1, 1, 0)]),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000004",
                layerIndex: 0,
                name: "Path",
            ),
        ),
        objectRecord(
            typeCode: 4,
            uuid: nurbsCurveUUID,
            data: nurbsCurveData(
                order: 3,
                knots: [0, 0, 1, 1],
                cvs: [(0, 0, 0), (1, 2, 0), (2, 0, 0)],
            ),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000005",
                layerIndex: 0,
                name: "Spline",
            ),
        ),
        objectRecord(
            typeCode: 4,
            uuid: arcCurveUUID,
            data: arcCurveData(
                center: (0, 0, 0),
                radius: 2,
                startAngle: 0,
                endAngle: Double.pi / 2,
            ),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000006",
                layerIndex: 0,
                name: "Arc",
            ),
        ),
        objectRecord(
            typeCode: 2,
            uuid: pointCloudUUID,
            data: pointCloudData(),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000007",
                layerIndex: 0,
                name: "Cloud",
            ),
        ),
        objectRecord(
            typeCode: 0x2000,
            uuid: textDotUUID,
            data: textDotData(point: (5, 6, 7), height: 12, label: "Hello", fontFace: "Arial"),
            attributes: attributesData(
                id: "60000000-0000-0000-0000-000000000008",
                layerIndex: 0,
                name: "Label",
            ),
        ),
        objectRecord(
            typeCode: 4,
            uuid: lineCurveUUID,
            data: lineCurveData((0, 0, 0), (1, 0, 0)),
            attributes: attributesData(
                id: blockObjectId,
                layerIndex: 0,
                name: "BlockLine",
            ),
        ),
        objectRecord(
            typeCode: 0x1000,
            uuid: instanceRefUUID,
            data: instanceReferenceData(parentId: blockId, translation: (10, 20, 30)),
            attributes: attributesData(
                id: referenceId,
                layerIndex: 0,
                name: "",
            ),
        ),
    ]
    file += tableChunk(0x1000_0013, records: objects)
    file += longChunk(0x1000_0099, [])
    file += longChunk(0x0000_7FFF, int64(0))
    return Data(file)
}

private func materialV6Data(
    id: String,
    name: String,
    diffuse: UInt32,
    transparency: Double,
    reflectivity: Double,
    ior: Double,
    userDatas: [[UInt8]],
) -> (data: [UInt8], userDatas: [[UInt8]]) {
    var component: [UInt8] = int32(0x0d)
    component += uuidBytes(id)
    component += int32(0)
    component += text(name)
    var body = anonymousChunk(major: 1, minor: 0, component)
    body += uuidBytes("99999999-9999-9999-9999-999999999999")
    body += le32(colorRef(127, 127, 127))
    body += le32(diffuse)
    body += le32(0)
    body += le32(colorRef(255, 255, 255))
    body += le32(0)
    body += le32(colorRef(255, 255, 255))
    body += float64(ior) + float64(reflectivity) + float64(0) + float64(transparency)
    body += anonymousChunk(major: 1, minor: 0, int32(0))
    body += int32(0)
    body += [0, 1]
    return (anonymousChunk(major: 1, minor: 0, body), userDatas)
}

private func v6MaterialFixture() -> Data {
    let layerId = "70000000-0000-0000-0000-000000000001"
    let materialId = "80000000-0000-0000-0000-000000000001"
    var file = Array("3D Geometry File Format 70      ".utf8)
    file += startChunk()
    file += propertiesTable(2_382_395_042)
    file += settingsTable(unitSystem: 4, metersPerUnit: 1, currentLayer: 0)
    file += longChunk(0x1000_0016, shortChunk(0xFFFF_FFFF))
    let paint = materialV6Data(
        id: materialId,
        name: "V6Paint",
        diffuse: colorRef(10, 20, 30),
        transparency: 0.2,
        reflectivity: 0.3,
        ior: 1.3,
        userDatas: [
            pbrUserData(
                baseColor: (0.5, 0.25, 0.75),
                metallic: 0.2,
                roughness: 0.9,
                opacity: 0.8,
            )
        ],
    )
    file += tableChunk(
        0x1000_0010,
        records: [
            materialRecord(paint.data, userDatas: paint.userDatas)
        ],
    )
    file += tableChunk(
        0x1000_0011,
        records: [
            layerRecord(
                layerData(
                    index: 0,
                    name: "Default",
                    color: colorRef(255, 255, 255),
                    visible: true,
                    renderMaterialIndex: 0,
                    id: layerId,
                )
            )
        ],
    )
    let mesh = meshData(
        vertices: [0, 0, 0, 1, 0, 0, 0, 1, 0],
        normals: [0, 0, 1, 0, 0, 1, 0, 0, 1],
        uvs: [0, 0, 1, 0, 0, 1],
        colors: [colorRef(255, 255, 255), colorRef(255, 255, 255), colorRef(255, 255, 255)],
        faceIndices: [0, 1, 2, 2],
    )
    file += tableChunk(
        0x1000_0013,
        records: [
            objectRecord(
                typeCode: 0x20,
                uuid: meshUUID,
                data: mesh,
                attributes: attributesData(
                    id: "90000000-0000-0000-0000-000000000001",
                    layerIndex: 0,
                    name: "Triangle",
                    materialSource: 0,
                ),
            )
        ],
    )
    file += longChunk(0x0000_7FFF, int64(0))
    return Data(file)
}

private func v4Fixture() -> Data {
    func chunk(_ typecode: UInt32, _ body: [UInt8]) -> [UInt8] {
        var content = body
        if typecode & 0x8000 != 0 {
            content += [0, 0, 0, 0]
        }
        return le32(typecode) + le32(UInt32(content.count)) + content
    }
    func short(_ typecode: UInt32, _ value: Int = 0) -> [UInt8] {
        le32(typecode) + le32(UInt32(bitPattern: Int32(value)))
    }
    func klass(_ uuid: String, _ data: [UInt8]) -> [UInt8] {
        var body = chunk(0x0002_FFFB, uuidBytes(uuid))
        body += chunk(0x0002_FFFC, data)
        body += short(0x8200_7FFF)
        return chunk(0x0002_7FFA, body)
    }
    var file = Array("3D Geometry File Format 40      ".utf8)
    file += chunk(0x0000_0001, Array("v4".utf8))
    var objectBody = short(0x8200_0071, 1)
    objectBody += klass(pointUUID, pointData(x: 1, y: 2, z: 3))
    objectBody += short(0x8200_007F)
    let record = chunk(0x2000_8070, objectBody)
    file += chunk(0x1000_0013, record + short(0xFFFF_FFFF))
    file += short(0x0000_7FFF)
    return Data(file)
}

@MainActor
private func node(_ root: Object3D, _ name: String) -> Object3D? {
    root.getObjectByName(name)
}

@MainActor
@Suite("Rhino3dmLoader")
struct Rhino3dmLoaderTests {
    @Test("Default properties and setters")
    func defaults() {
        let loader = Rhino3dmLoader()
        #expect(loader.libraryPath == "")
        #expect(loader.workerLimit == 4)
        #expect(loader.subdivisionLevel == 3)
        #expect(loader.url == "")
        #expect(loader.materials.isEmpty)
        #expect(loader.warnings.isEmpty)
        let chained =
            loader
            .setLibraryPath("https://example.com/rhino/")
            .setWorkerLimit(2)
            .setSubdivisionLevel(1)
        #expect(chained === loader)
        #expect(loader.libraryPath == "https://example.com/rhino/")
        #expect(loader.workerLimit == 2)
        #expect(loader.subdivisionLevel == 1)
        let manager = LoadingManager()
        let managed = Rhino3dmLoader(manager: manager)
        #expect(managed.manager === manager)
        loader.debug()
    }

    @Test("Invalid data throws")
    func invalidData() {
        let loader = Rhino3dmLoader()
        #expect(throws: (any Error).self) { try loader.parse(Data()) }
        #expect(throws: (any Error).self) { try loader.parse(Data(repeating: 0, count: 64)) }
        var truncated = Array("3D Geometry File Format 70      ".utf8)
        truncated += longChunk(0x0000_0001, Array("x".utf8))
        truncated += le32(0x1000_0014) + int64(1_000_000)
        #expect(throws: (any Error).self) { try loader.parse(Data(truncated)) }
        #expect(throws: (any Error).self) {
            try loader.parse("3D Geometry File Format 70      ".data(using: .utf8)!)
        }
    }

    @Test("Converts a scene fixture")
    func sceneConversion() throws {
        let loader = Rhino3dmLoader()
        let root = try loader.parse(sceneFixture())

        #expect(root.name == "")
        #expect(abs(root.rotation.x + CGFloat.pi / 2) < 1e-5)
        #expect(root.scale.x == 0.001)
        #expect(abs(root.scale.y - 0.001) < 1e-7)
        #expect(root.userData["objectType"] as? String == "File3dm")
        let settings = root.userData["settings"] as? [String: Any]
        #expect(settings?["units"] as? String == "millimeters")
        #expect(settings?["metersPerUnit"] as? Double == 0.001)
        #expect(settings?["unitSystem"] as? Int == 2)
        #expect(settings?["currentLayerIndex"] as? Int == 0)
        let userWarnings = root.userData["warnings"] as? [[String: Any]]
        #expect(userWarnings?.count == loader.warnings.count)

        let layers = root.userData["layers"] as? [[String: Any]]
        #expect(layers?.count == 2)
        #expect(layers?[0]["name"] as? String == "Default")
        #expect(layers?[0]["visible"] as? Bool == true)
        #expect(layers?[0]["renderMaterialIndex"] as? Int == 0)
        #expect(layers?[1]["name"] as? String == "Hidden")
        #expect(layers?[1]["visible"] as? Bool == false)
        let layerColor = layers?[0]["color"] as? [String: Any]
        #expect(layerColor?["r"] as? Int == 255)

        #expect(root.children.count == 11)
        #expect(root.children.filter { $0.type == "PointLight" }.count == 1)
        #expect(root.children.filter { $0.type == "DirectionalLight" }.count == 1)

        let quad = try #require(node(root, "Quad") as? Mesh)
        #expect(quad.type == "Mesh")
        #expect(quad.geometry.attributes["position"]?.count == 4)
        #expect(quad.geometry.attributes["normal"]?.count == 4)
        #expect(quad.geometry.attributes["uv"]?.count == 4)
        #expect(quad.geometry.attributes["color"]?.count == 4)
        #expect(quad.geometry.index?.count == 6)
        #expect(quad.castShadow == false)
        #expect(quad.receiveShadow == true)
        #expect(quad.userData["objectType"] as? String == "Mesh")
        let quadAttributes = quad.userData["attributes"] as? [String: Any]
        #expect(quadAttributes?["name"] as? String == "Quad")
        #expect(quadAttributes?["castsShadows"] as? Bool == false)
        #expect(quadAttributes?["receivesShadows"] as? Bool == true)
        #expect(quadAttributes?["materialSourceName"] as? String == "ObjectMaterialSource_MaterialFromLayer")
        #expect(quadAttributes?["colorSourceName"] as? String == "ObjectColorSource_ColorFromLayer")
        let drawColor = quadAttributes?["drawColor"] as? [String: Any]
        #expect(drawColor?["r"] as? Int == 255)
        #expect(drawColor?["g"] as? Int == 0)
        #expect(quad.geometry.attributes["color"] is Float32BufferAttribute)
        let quadMaterial = try #require(quad.material as? MeshPhysicalMaterial)
        #expect(quadMaterial.name == "Paint")
        #expect(abs(quadMaterial.color.r - CGFloat(0x33) / 255) < 1e-5)
        #expect(abs(quadMaterial.color.g - CGFloat(0x66) / 255) < 1e-5)
        #expect(abs(quadMaterial.color.b - CGFloat(0x99) / 255) < 1e-5)
        #expect(quadMaterial.side == DoubleSide)
        #expect(quadMaterial.vertexColors == true)
        #expect(quadMaterial.flatShading == true)
        #expect(abs(quadMaterial.reflectivity - 0.6) < 1e-5)
        #expect(abs(quadMaterial.ior - (1.0 + 0.4 * 0.6) / (1.0 - 0.4 * 0.6)) < 1e-5)
        #expect(abs(quadMaterial.metalness - 0.8) < 1e-5)
        #expect(abs(quadMaterial.roughness - 0.3) < 1e-5)
        #expect(abs(quadMaterial.opacity - 0.9) < 1e-5)
        #expect(quadMaterial.transparent == true)
        #expect(abs(quadMaterial.color.r - 0.2) < 1e-5)
        #expect(abs(quadMaterial.color.g - 0.4) < 1e-5)
        #expect(abs(quadMaterial.color.b - 0.6) < 1e-5)
        #expect(quadMaterial.userData["id"] as? String == "20000000-0000-0000-0000-000000000001")
        #expect(quad.geometry.attributes["position"] is Float32BufferAttribute)
        let uv = try #require(quad.geometry.attributes["uv"] as? Float32BufferAttribute)
        #expect(uv.getX(2) == 1)
        #expect(uv.getY(2) == 1)

        let box = try #require(node(root, "Box") as? Mesh)
        #expect(box.geometry.attributes["position"]?.count == 3)
        #expect(box.geometry.attributes["normal"]?.count == 3)
        #expect(box.geometry.attributes["uv"]?.count == 3)
        #expect(box.geometry.index?.count == 3)
        #expect(box.geometry.hasAttribute("color"))
        let boxPositions = try #require(box.geometry.attributes["position"] as? Float32BufferAttribute)
        #expect(abs(boxPositions.getX(0)) < 1e-5)
        #expect(abs(boxPositions.getY(1)) < 1e-5)
        #expect(abs(boxPositions.getZ(2) - 0) < 1e-5)
        let boxColors = try #require(box.geometry.attributes["color"] as? Float32BufferAttribute)
        #expect(boxColors.count == 3)
        #expect(abs(boxColors.getX(0) - 1) < 1e-5)
        #expect(abs(boxColors.getY(1) - 1) < 1e-5)
        #expect(abs(boxColors.getZ(2) - 1) < 1e-5)
        let steel = try #require(box.material as? MeshPhysicalMaterial)
        #expect(steel.name == "Steel")
        #expect(abs(steel.color.r - CGFloat(128) / 255) < 1e-5)
        #expect(steel.vertexColors == true)
        #expect(steel.transparent == false)
        #expect(abs(steel.opacity - 1) < 1e-5)

        let dot = try #require(node(root, "Dot") as? Points)
        #expect(dot.visible == false)
        #expect(dot.geometry.attributes["position"]?.count == 1)
        let dotPosition = try #require(dot.geometry.attributes["position"] as? Float32BufferAttribute)
        #expect(dotPosition.getX(0) == 3)
        #expect(dotPosition.getY(0) == 4)
        #expect(dotPosition.getZ(0) == 5)
        let dotColor = try #require(dot.geometry.attributes["color"] as? Float32BufferAttribute)
        #expect(dotColor.getY(0) == 1)
        #expect(dotColor.getX(0) == 0)
        let dotMaterial = try #require(dot.material as? PointsMaterial)
        #expect(dotMaterial.vertexColors == true)
        #expect(dotMaterial.size == 2)
        #expect(dotMaterial.sizeAttenuation == false)
        let dotAttributes = dot.userData["attributes"] as? [String: Any]
        #expect(dotAttributes?["colorSourceName"] as? String == "ObjectColorSource_ColorFromObject")
        #expect(dotAttributes?["materialSourceName"] as? String == "ObjectMaterialSource_MaterialFromObject")
        let dotDraw = dotAttributes?["drawColor"] as? [String: Any]
        #expect(dotDraw?["g"] as? Int == 255)

        let path = try #require(node(root, "Path") as? Line)
        #expect(path.type == "Line")
        #expect(path.geometry.attributes["position"]?.count == 3)
        let pathMaterial = try #require(path.material as? LineBasicMaterial)
        #expect(pathMaterial.color.r == 1)
        #expect(pathMaterial.color.g == 0)

        let spline = try #require(node(root, "Spline") as? Line)
        let splinePositions = try #require(spline.geometry.attributes["position"] as? Float32BufferAttribute)
        #expect(splinePositions.count >= 2)
        #expect(abs(splinePositions.getX(0)) < 1e-5)
        #expect(abs(splinePositions.getY(0)) < 1e-5)
        #expect(abs(splinePositions.getX(splinePositions.count - 1) - 2) < 1e-5)
        #expect(abs(splinePositions.getY(splinePositions.count - 1)) < 1e-5)

        let arc = try #require(node(root, "Arc") as? Line)
        let arcPositions = try #require(arc.geometry.attributes["position"] as? Float32BufferAttribute)
        #expect(arcPositions.count == 18)
        #expect(abs(arcPositions.getX(0) - 2) < 1e-5)
        #expect(abs(arcPositions.getY(0)) < 1e-5)
        #expect(abs(arcPositions.getX(17)) < 1e-4)
        #expect(abs(arcPositions.getY(17) - 2) < 1e-4)

        let cloud = try #require(node(root, "Cloud") as? Points)
        #expect(cloud.geometry.attributes["position"]?.count == 2)
        let cloudColor = try #require(cloud.geometry.attributes["color"] as? Float32BufferAttribute)
        #expect(cloudColor.getY(0) == 1)
        #expect(cloudColor.getZ(1) == 1)
        let cloudMaterial = try #require(cloud.material as? PointsMaterial)
        #expect(cloudMaterial.vertexColors == true)

        let label = try #require(node(root, "Label") as? Sprite)
        #expect(abs(label.position.x - 5) < 1e-5)
        #expect(abs(label.position.y - 6) < 1e-5)
        #expect(abs(label.position.z - 7) < 1e-5)
        #expect(label.userData["text"] as? String == "Hello")
        #expect(label.userData["fontHeight"] as? Int == 12)
        #expect(label.userData["fontFace"] as? String == "Arial")
        let labelMaterial = try #require(label.material as? SpriteMaterial)
        #expect(labelMaterial.depthTest == false)

        let pointLight = try #require(root.children.first { $0.type == "PointLight" } as? PointLight)
        #expect(abs(pointLight.intensity - 0.75) < 1e-5)
        #expect(abs(pointLight.color.r - 1) < 1e-5)
        #expect(abs(pointLight.color.g - 200.0 / 255.0) < 1e-4)
        #expect(abs(pointLight.position.x - 1) < 1e-5)
        #expect(abs(pointLight.position.y - 2) < 1e-5)
        #expect(abs(pointLight.position.z - 3) < 1e-5)
        #expect(pointLight.castShadow == false)
        #expect(abs(pointLight.shadow.normalBias - 0.1) < 1e-5)
        let pointLightAttributes = pointLight.userData["attributes"] as? [String: Any]
        #expect(pointLightAttributes?["castsShadows"] as? Bool == false)

        let sun = try #require(root.children.first { $0.type == "DirectionalLight" } as? DirectionalLight)
        #expect(abs(sun.intensity - 0.5) < 1e-5)
        #expect(abs(sun.position.y - 10) < 1e-5)
        #expect(abs(sun.target.position.x - 1) < 1e-5)
        #expect(sun.castShadow == true)

        #expect(loader.materials.count == 4)
        #expect(loader.materials.contains { $0.name == "Paint" })
        #expect(loader.materials.contains { $0.name == "Steel" })
        #expect(loader.materials.contains { $0 is PointsMaterial })
        #expect(loader.materials.contains { $0 is LineBasicMaterial })

        let wrapper = try #require(
            root.children.first {
                $0.children.contains { $0.name == "BlockLine" }
            }
        )
        #expect(abs(wrapper.position.x - 10) < 1e-5)
        #expect(abs(wrapper.position.y - 20) < 1e-5)
        #expect(abs(wrapper.position.z - 30) < 1e-5)
        let instanceLine = try #require(wrapper.children.first as? Line)
        #expect(instanceLine.name == "BlockLine")
        #expect(root.children.contains { $0.name == "BlockLine" } == false)

        #expect(loader.warnings.contains { ($0["type"] as? String) == "unsupported chunk" })
        #expect(
            loader.warnings.contains {
                ($0["type"] as? String) == "no conversion"
                    && (($0["message"] as? String) ?? "").contains("LightStyle_WorldLinear")
            }
        )
    }

    @Test("Parses a version 4 archive with four byte chunk lengths")
    func version4() throws {
        let loader = Rhino3dmLoader()
        let root = try loader.parse(v4Fixture())
        #expect(root.children.count == 1)
        let points = try #require(root.children.first as? Points)
        let positions = try #require(points.geometry.attributes["position"] as? Float32BufferAttribute)
        #expect(positions.getX(0) == 1)
        #expect(positions.getY(0) == 2)
        #expect(positions.getZ(0) == 3)
        #expect(root.scale.x == 1)
    }

    @Test("Parses callbacks and async entry points")
    func asyncEntryPoints() async throws {
        let loader = Rhino3dmLoader()
        let data = sceneFixture()
        let parsed = try await loader.parseAsync(data)
        #expect(parsed.children.count == 11)
        let viaAny = loader.parse(data as Any)
        #expect((viaAny as? Object3D)?.children.count == 11)
        var callbackCount = 0
        loader.parse(
            data,
            onLoad: { object in
                callbackCount = object.children.count
            },
            onError: { _ in
                callbackCount = -1
            },
        )
        #expect(callbackCount == 11)
        var errorCount = 0
        loader.parse(
            Data(),
            onLoad: { _ in
                errorCount = -1
            },
            onError: { _ in
                errorCount += 1
            },
        )
        #expect(errorCount == 1)
        let decoded = try await loader.decodeObjects(data, "fixture.3dm")
        #expect(decoded.children.count == 11)
    }

    @Test("Parses a version 6 material record")
    func version6Material() throws {
        let loader = Rhino3dmLoader()
        let root = try loader.parse(v6MaterialFixture())
        #expect(root.scale.x == 1)
        let triangle = try #require(node(root, "Triangle") as? Mesh)
        let material = try #require(triangle.material as? MeshPhysicalMaterial)
        #expect(material.name == "V6Paint")
        #expect(abs(material.color.r - 0.5) < 1e-5)
        #expect(abs(material.color.g - 0.25) < 1e-5)
        #expect(abs(material.color.b - 0.75) < 1e-5)
        #expect(abs(material.metalness - 0.2) < 1e-5)
        #expect(abs(material.roughness - 0.9) < 1e-5)
        #expect(abs(material.opacity - 0.8) < 1e-5)
        #expect(material.transparent == true)
        #expect(abs(material.reflectivity - 0.3) < 1e-5)
        #expect(material.flatShading == true)
        #expect(material.userData["id"] as? String == "80000000-0000-0000-0000-000000000001")
        #expect(loader.warnings.isEmpty)
    }

    @Test("Loads a 3DM file from a file URL")
    func fileURL() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Rhino3dmFixture-\(UUID().uuidString).3dm")
        try sceneFixture().write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let loader = Rhino3dmLoader()
        let typed: Object3D = try await loader.loadAsync(url.absoluteString, onProgress: nil)
        #expect(typed.children.count == 11)
        #expect(loader.url == url.absoluteString)

        let loader2 = Rhino3dmLoader()
        let anyResult = try await loader2.loadAsync(url.absoluteString) as? Object3D
        #expect(anyResult?.children.count == 11)

        var callbackCount = 0
        let loader3 = Rhino3dmLoader()
        loader3.load(
            url.absoluteString,
            { object in
                callbackCount = object.children.count
            },
            nil,
            { _ in
                callbackCount = -1
            },
        )
        for _ in 0..<100 where callbackCount == 0 {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        #expect(callbackCount == 11)
    }

    @Test("Dispose clears cached state")
    func dispose() throws {
        let loader = Rhino3dmLoader()
        _ = try loader.parse(sceneFixture())
        #expect(!loader.materials.isEmpty)
        #expect(!loader.warnings.isEmpty)
        loader.dispose()
        #expect(loader.materials.isEmpty)
        #expect(loader.warnings.isEmpty)
    }
}
