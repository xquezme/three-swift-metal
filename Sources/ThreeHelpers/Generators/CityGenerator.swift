import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Generates a city block grid with towers, sidewalks, roads, and street furniture.
///
/// ```js
/// const city = new CityGenerator( { blocksX: 2, blocksZ: 2 } ).build();
/// ```
///
/// ```swift
/// let city = CityGenerator(parameters: options).build()
/// ```
@MainActor
public final class CityGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: CGFloat = 1
        public var street: CGFloat = 22
        public var lot: CGFloat = 30
        public var lotsX: Int = 3
        public var lotsZ: Int = 2
        public var blocksX: Int = 2
        public var blocksZ: Int = 2
        public var curbHeight: CGFloat = 0.15
        public var curbRadius: CGFloat = 5
        public var sidewalkWidth: CGFloat = 5

        public init() {}
    }

    /// Derived block and city dimensions.
    public struct Layout: Sendable {
        public let street: CGFloat
        public let lot: CGFloat
        public let lotsX: Int
        public let lotsZ: Int
        public let blocksX: Int
        public let blocksZ: Int
        public let blockW: CGFloat
        public let blockD: CGFloat
        public let sidewalkWidth: CGFloat
        public let innerLotX: CGFloat
        public let innerLotZ: CGFloat
        public let cityW: CGFloat
        public let cityD: CGFloat
    }

    /// A tower box recorded during build for proxy generation.
    public struct Tower: Sendable {
        public var x: CGFloat
        public var y: CGFloat
        public var z: CGFloat
        public var w: CGFloat
        public var h: CGFloat
        public var d: CGFloat
    }

    public static let defaults = Options()
    public var parameters: Options
    public private(set) var layout: Layout
    public var generators: [SkyscraperGenerator] = []
    public var towers: [Tower] = []
    public var group: Group?

    public init(parameters: Options = Options()) {
        self.parameters = parameters
        layout = CityGenerator.makeLayout(parameters)
    }

    /// Builds the city group and returns it.
    public func build(materials: [String: Material] = [:]) -> Group {
        dispose()
        let group = Group()
        group.name = "City"
        let layout = self.layout
        let curb = parameters.curbHeight
        let sw = parameters.sidewalkWidth
        let random = CityGenerator.makeRandom(UInt32(bitPattern: Int32(parameters.seed)))
        let roadMaterial = materials["road"] ?? createRoadMaterial(layout: layout)
        let buildingMaterial = materials["building"] ?? createBuildingMaterial(layout: layout, seed: parameters.seed)
        if layout.cityW > 0 && layout.cityD > 0 {
            let road = BoxGeometry(layout.cityW, max(0.05, curb * 0.25), layout.cityD)
            road.translate(0, -curb / 2, 0)
            let roadMesh = Mesh(road, roadMaterial)
            roadMesh.name = "Road"
            roadMesh.receiveShadow = true
            group.add(roadMesh)
        }
        for bx in 0..<layout.blocksX {
            for bz in 0..<layout.blocksZ {
                let blockX = -layout.cityW / 2 + CGFloat(bx) * (layout.blockW + layout.street)
                let blockZ = -layout.cityD / 2 + CGFloat(bz) * (layout.blockD + layout.street)
                if curb > 0 {
                    let slab = BoxGeometry(layout.blockW, curb, layout.blockD)
                    slab.translate(blockX + layout.blockW / 2, curb / 2, blockZ + layout.blockD / 2)
                    let sidewalk = Mesh(slab, buildingMaterial)
                    sidewalk.name = "Sidewalk"
                    sidewalk.receiveShadow = true
                    group.add(sidewalk)
                }
                for lx in 0..<layout.lotsX {
                    for lz in 0..<layout.lotsZ {
                        let farm = max(layout.innerLotX, 1)
                        let depthLot = max(layout.innerLotZ, 1)
                        let cx = blockX + sw + (CGFloat(lx) + 0.5) * farm
                        let cz = blockZ + sw + (CGFloat(lz) + 0.5) * depthLot
                        var options = SkyscraperGenerator.Options()
                        options.seed = parameters.seed + CGFloat(bx * 97 + bz * 53 + lx * 17 + lz * 7)
                        options.totalHeight = 28 + random() * 42
                        options.floorHeight = 3.6
                        options.bayWidth = 2.6
                        options.width = max(4, farm * 0.72)
                        options.depth = max(4, depthLot * 0.72)
                        let generator = SkyscraperGenerator(parameters: options)
                        let mesh = generator.build()
                        mesh.position.x = cx
                        mesh.position.y = curb
                        mesh.position.z = cz
                        group.add(mesh)
                        generators.append(generator)
                        let height = mesh.geometry.boundingBox?.max.y ?? options.totalHeight
                        towers.append(
                            Tower(
                                x: cx,
                                y: curb + height / 2,
                                z: cz,
                                w: options.width,
                                h: height,
                                d: options.depth,
                            )
                        )
                    }
                }
            }
        }
        self.group = group
        return group
    }

    /// Builds a simple instanced box proxy for the generated towers.
    public func buildProxy() -> InstancedMesh {
        let material = MeshStandardMaterial()
        material.roughness = 0.4
        material.metalness = 0.4
        material.color = Color(0x817b73)
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), material, max(towers.count, 1))
        mesh.name = "CityProxy"
        for (index, tower) in towers.enumerated() {
            var matrix = Matrix4()
            matrix.makeScale(tower.w, tower.h, tower.d)
            matrix.setPosition(tower.x, tower.y, tower.z)
            mesh.setMatrixAt(index, matrix)
        }
        mesh.count = towers.count
        mesh.castShadow = true
        mesh.receiveShadow = true
        mesh.computeBoundingSphere()
        return mesh
    }

    /// Releases generated geometry and groups.
    public func dispose() {
        for generator in generators {
            generator.dispose()
        }
        generators.removeAll()
        group?.traverse { object in
            (object as? Mesh)?.dispose()
        }
        group = nil
        towers.removeAll()
    }

    private static func makeLayout(_ p: Options) -> Layout {
        let blockW = CGFloat(p.lotsX) * p.lot
        let blockD = CGFloat(p.lotsZ) * p.lot
        let innerLotX = (blockW - 2 * p.sidewalkWidth) / CGFloat(max(p.lotsX, 1))
        let innerLotZ = (blockD - 2 * p.sidewalkWidth) / CGFloat(max(p.lotsZ, 1))
        let cityW = CGFloat(p.blocksX) * blockW + CGFloat(max(p.blocksX - 1, 0)) * p.street
        let cityD = CGFloat(p.blocksZ) * blockD + CGFloat(max(p.blocksZ - 1, 0)) * p.street
        return Layout(
            street: p.street,
            lot: p.lot,
            lotsX: p.lotsX,
            lotsZ: p.lotsZ,
            blocksX: p.blocksX,
            blocksZ: p.blocksZ,
            blockW: blockW,
            blockD: blockD,
            sidewalkWidth: p.sidewalkWidth,
            innerLotX: innerLotX,
            innerLotZ: innerLotZ,
            cityW: cityW,
            cityD: cityD,
        )
    }

    private static func makeRandom(_ seed: UInt32) -> () -> CGFloat {
        var s = seed == 0 ? UInt32(1) : seed
        return {
            s = s &+ 0x6D2B_79F5
            var t = (s ^ (s >> 15)) &* (s | 1)
            t = (t &+ ((t ^ (t >> 7)) &* (t | 61))) ^ t
            return CGFloat((t ^ (t >> 14)) >> 0) / 4_294_967_296
        }
    }
}

/// Creates a standard building material for city blocks.
@MainActor
public func createBuildingMaterial(
    layout: CityGenerator.Layout,
    seed: CGFloat = 0,
    options: [String: Any] = [:],
) -> MeshStandardMaterial {
    let colorValue = pickBuildingColor(seed)
    let material = MeshStandardMaterial()
    material.color = Color(colorValue)
    material.roughness = 0.75
    material.metalness = 0.05
    material.name = "CityBuildingMaterial"
    return material
}

/// Creates a standard road surface material for city blocks.
@MainActor
public func createRoadMaterial(layout: CityGenerator.Layout) -> MeshStandardMaterial {
    let material = MeshStandardMaterial()
    material.color = Color(0x303236)
    material.roughness = 0.92
    material.metalness = 0
    material.name = "CityRoadMaterial"
    return material
}
