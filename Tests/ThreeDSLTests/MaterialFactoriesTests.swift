import Testing
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("ThreeDSL material factories")
struct MaterialFactoriesTests {
    @Test("Material factories return matching classes with class defaults")
    func factoryDefaults() {
        let basic: Material = Material.basic()
        #expect(basic is MeshBasicMaterial)
        let basicDefaults = MeshBasicMaterial()
        #expect((basic as? MeshBasicMaterial)?.color == basicDefaults.color)
        #expect((basic as? MeshBasicMaterial)?.type == "MeshBasicMaterial")

        let lambert: Material = Material.lambert()
        #expect(lambert is MeshLambertMaterial)
        let lambertDefaults = MeshLambertMaterial()
        #expect((lambert as? MeshLambertMaterial)?.color == lambertDefaults.color)
        #expect((lambert as? MeshLambertMaterial)?.emissive == lambertDefaults.emissive)

        let phong: Material = Material.phong()
        #expect(phong is MeshPhongMaterial)
        let phongDefaults = MeshPhongMaterial()
        #expect((phong as? MeshPhongMaterial)?.color == phongDefaults.color)
        #expect((phong as? MeshPhongMaterial)?.specular == phongDefaults.specular)
        #expect((phong as? MeshPhongMaterial)?.shininess == 30)
        #expect((phong as? MeshPhongMaterial)?.shininess == phongDefaults.shininess)

        let standard: Material = Material.standard()
        #expect(standard is MeshStandardMaterial)
        let standardDefaults = MeshStandardMaterial()
        #expect((standard as? MeshStandardMaterial)?.color == standardDefaults.color)
        #expect((standard as? MeshStandardMaterial)?.roughness == 1)
        #expect((standard as? MeshStandardMaterial)?.metalness == 0)
        #expect((standard as? MeshStandardMaterial)?.roughness == standardDefaults.roughness)
        #expect((standard as? MeshStandardMaterial)?.metalness == standardDefaults.metalness)

        let physical: Material = Material.physical()
        #expect(physical is MeshPhysicalMaterial)
        let physicalDefaults = MeshPhysicalMaterial()
        #expect((physical as? MeshPhysicalMaterial)?.color == physicalDefaults.color)
        #expect((physical as? MeshPhysicalMaterial)?.roughness == physicalDefaults.roughness)
        #expect((physical as? MeshPhysicalMaterial)?.metalness == physicalDefaults.metalness)
        #expect((physical as? MeshPhysicalMaterial)?.clearcoat == 0)
        #expect((physical as? MeshPhysicalMaterial)?.ior == 1.5)
        #expect((physical as? MeshPhysicalMaterial)?.clearcoat == physicalDefaults.clearcoat)
        #expect((physical as? MeshPhysicalMaterial)?.ior == physicalDefaults.ior)

        let toon: Material = Material.toon()
        #expect(toon is MeshToonMaterial)
        let toonDefaults = MeshToonMaterial()
        #expect((toon as? MeshToonMaterial)?.color == toonDefaults.color)
        #expect((toon as? MeshToonMaterial)?.gradientMap == nil)

        let normal: Material = Material.normal()
        #expect(normal is MeshNormalMaterial)
        let normalDefaults = MeshNormalMaterial()
        #expect((normal as? MeshNormalMaterial)?.flatShading == normalDefaults.flatShading)
        #expect((normal as? MeshNormalMaterial)?.bumpScale == normalDefaults.bumpScale)

        let matcap: Material = Material.matcap()
        #expect(matcap is MeshMatcapMaterial)
        let matcapDefaults = MeshMatcapMaterial()
        #expect((matcap as? MeshMatcapMaterial)?.color == matcapDefaults.color)
        #expect((matcap as? MeshMatcapMaterial)?.matcap == nil)

        let points: Material = Material.points()
        #expect(points is PointsMaterial)
        let pointsDefaults = PointsMaterial()
        #expect((points as? PointsMaterial)?.color == pointsDefaults.color)
        #expect((points as? PointsMaterial)?.size == 1)
        #expect((points as? PointsMaterial)?.sizeAttenuation == true)
        #expect((points as? PointsMaterial)?.size == pointsDefaults.size)
        #expect((points as? PointsMaterial)?.sizeAttenuation == pointsDefaults.sizeAttenuation)

        let lineBasic: Material = Material.lineBasic()
        #expect(lineBasic is LineBasicMaterial)
        let lineDefaults = LineBasicMaterial()
        #expect((lineBasic as? LineBasicMaterial)?.color == lineDefaults.color)
        #expect((lineBasic as? LineBasicMaterial)?.linewidth == 1)
        #expect((lineBasic as? LineBasicMaterial)?.linewidth == lineDefaults.linewidth)

        let sprite: Material = Material.sprite()
        #expect(sprite is SpriteMaterial)
        let spriteDefaults = SpriteMaterial()
        #expect((sprite as? SpriteMaterial)?.color == spriteDefaults.color)
        #expect((sprite as? SpriteMaterial)?.transparent == true)
        #expect((sprite as? SpriteMaterial)?.rotation == spriteDefaults.rotation)

        let shadow: Material = Material.shadow()
        #expect(shadow is ShadowMaterial)
        let shadowDefaults = ShadowMaterial()
        #expect((shadow as? ShadowMaterial)?.color == Color(0x000000))
        #expect((shadow as? ShadowMaterial)?.transparent == true)
        #expect((shadow as? ShadowMaterial)?.color == shadowDefaults.color)
    }

    @Test("Factory arguments update material properties")
    func factoryArguments() {
        let phong = Material.phong(color: 0x112233, specular: 0x445566, shininess: 12)
        #expect(phong.type == "MeshPhongMaterial")
        #expect(phong.color == Color(0x112233))
        #expect(phong.specular == Color(0x445566))
        #expect(phong.shininess == 12)

        let standard = Material.standard(color: 0x00ff00, roughness: 0.4, metalness: 0.25)
        #expect(standard.type == "MeshStandardMaterial")
        #expect(standard.color == Color(0x00ff00))
        #expect(standard.roughness == 0.4)
        #expect(standard.metalness == 0.25)

        let physical = Material.physical(
            color: 0x336699,
            roughness: 0.3,
            metalness: 0.8,
            clearcoat: 0.75,
            ior: 1.33,
        )
        #expect(physical.type == "MeshPhysicalMaterial")
        #expect(physical.color == Color(0x336699))
        #expect(physical.roughness == 0.3)
        #expect(physical.metalness == 0.8)
        #expect(physical.clearcoat == 0.75)
        #expect(physical.ior == 1.33)

        let points = Material.points(color: 0xff00ff, size: 2.5, sizeAttenuation: false)
        #expect(points.type == "PointsMaterial")
        #expect(points.color == Color(0xff00ff))
        #expect(points.size == 2.5)
        #expect(points.sizeAttenuation == false)

        let line = Material.lineBasic(color: 0x00ffff, linewidth: 3)
        #expect(line.type == "LineBasicMaterial")
        #expect(line.color == Color(0x00ffff))
        #expect(line.linewidth == 3)

        let shadow = Material.shadow(color: 0x102030)
        #expect(shadow.type == "ShadowMaterial")
        #expect(shadow.color == Color(0x102030))
    }

    @Test("Factory colors accept hex, Color, and CSS strings")
    func colorConversions() {
        let hex = Material.basic(color: 0xff0000)
        let color = Material.basic(color: Color(0x00ff00))
        let string = Material.basic(color: "#0000ff")

        #expect(hex.color == Color(0xff0000))
        #expect(color.color == Color(0x00ff00))
        #expect(string.color == Color("#0000ff"))
    }

    @Test("Material builder closure produces Material values")
    func materialBuilder() {
        let factoryMesh = Mesh(geometry: .box()) {
            .standard(color: 0x00ff00, roughness: 0.4, metalness: 0.2)
        }
        #expect(factoryMesh.material is MeshStandardMaterial)
        let factoryStandard = factoryMesh.material as? MeshStandardMaterial
        #expect(factoryStandard?.color == Color(0x00ff00))
        #expect(factoryStandard?.roughness == 0.4)
        #expect(factoryStandard?.metalness == 0.2)

        let parametersMesh = Mesh(geometry: .box(1, 1, 1)) {
            MeshStandardMaterial(parameters: .init(color: 0x00ff00))
        }
        #expect(parametersMesh.material is MeshStandardMaterial)
        #expect((parametersMesh.material as? MeshStandardMaterial)?.color == Color(0x00ff00))

        let directMesh = Mesh(
            geometry: .box(),
            material: .phong(color: 0x336699, specular: 0x111111, shininess: 12),
        )
        #expect(directMesh.material is MeshPhongMaterial)
        #expect((directMesh.material as? MeshPhongMaterial)?.shininess == 12)
    }

    @Test("Material array builder collects materials")
    func materialArrayBuilder() {
        let includeSecond = true
        let materials = Material.array {
            .basic(color: 0xff0000)
            if includeSecond {
                .standard(color: 0x00ff00)
            }
            for index in 0..<2 {
                .lambert(color: index == 0 ? 0x0000ff : 0xffff00)
            }
        }
        #expect(materials.count == 4)
        #expect(materials[0] is MeshBasicMaterial)
        #expect(materials[1] is MeshStandardMaterial)
        #expect(materials[2] is MeshLambertMaterial)
        #expect(materials[3] is MeshLambertMaterial)
        #expect((materials[0] as? MeshBasicMaterial)?.color == Color(0xff0000))

        let mesh = Mesh.withMaterials(geometry: .box()) {
            Material.basic(color: 0xff0000)
            Material.basic(color: 0x0000ff)
        }
        #expect(mesh.materialArray?.count == 2)
        #expect((mesh.materialArray?[0] as? MeshBasicMaterial)?.color == Color(0xff0000))
        #expect((mesh.materialArray?[1] as? MeshBasicMaterial)?.color == Color(0x0000ff))
        #expect(mesh.geometry is BoxGeometry)
    }
}
