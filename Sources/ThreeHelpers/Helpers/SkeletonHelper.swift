import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A helper object to assist with visualizing a `Skeleton`.
///
/// ```js
/// const helper = new THREE.SkeletonHelper( skinnedMesh );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = SkeletonHelper(skinnedMesh)
/// scene.add(helper)
/// ```
@MainActor
@ThreeFlag("isSkeletonHelper")
open class SkeletonHelper: LineSegments {
    /// The object being visualized.
    public var root: Object3D

    /// The list of bones that the helper visualizes.
    public var bones: [Bone]

    public required init() {
        root = Object3D()
        bones = []
        super.init()
        configure(root: Object3D())
    }

    /// Creates a skeleton helper for the given object.
    public convenience init(_ object: Object3D) {
        self.init()
        configure(root: object)
    }

    private func configure(root: Object3D) {
        let bones = Self.boneList(root)
        var vertices: [CGFloat] = []
        var colors: [CGFloat] = []
        for bone in bones where bone.parent is Bone {
            vertices.append(contentsOf: [0, 0, 0, 0, 0, 0])
            colors.append(contentsOf: [0, 0, 0, 0, 0, 0])
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
        geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
        self.geometry = geometry
        material = LineBasicMaterial(
            parameters: .init(
                vertexColors: true,
                transparent: true,
                depthTest: false,
                depthWrite: false,
                toneMapped: false,
            )
        )
        type = "SkeletonHelper"
        self.root = root
        self.bones = bones
        matrix.copy(root.matrixWorld)
        matrixAutoUpdate = false
        setColors(Color(0x0000ff), Color(0x00ff00))
    }

    private static func boneList(_ object: Object3D) -> [Bone] {
        var list: [Bone] = []
        if let bone = object as? Bone {
            list.append(bone)
        }
        for child in object.children {
            list.append(contentsOf: boneList(child))
        }
        return list
    }

    open override func updateMatrixWorld(_ force: Bool = false) {
        matrix.copy(root.matrixWorld)
        let geometry = self.geometry
        guard let position = geometry.attributes["position"] as? BufferAttribute else {
            super.updateMatrixWorld(force)
            return
        }
        var matrixWorldInv = root.matrixWorld
        matrixWorldInv.invert()
        var j = 0
        for bone in bones {
            if let parent = bone.parent, parent is Bone {
                var boneMatrix = Matrix4()
                boneMatrix.multiplyMatrices(matrixWorldInv, bone.matrixWorld)
                var vector = Vector3()
                vector.setFromMatrixPosition(boneMatrix)
                position.setXYZ(j, vector.x, vector.y, vector.z)

                boneMatrix.multiplyMatrices(matrixWorldInv, parent.matrixWorld)
                vector.setFromMatrixPosition(boneMatrix)
                position.setXYZ(j + 1, vector.x, vector.y, vector.z)
                j += 2
            }
        }
        position.needsUpdate = true
        super.updateMatrixWorld(force)
    }

    /// Defines the two alternating bone line colors.
    @discardableResult
    public func setColors(_ color1: Color, _ color2: Color) -> Self {
        guard let colorAttribute = geometry.attributes["color"] as? BufferAttribute else {
            return self
        }
        var index = 0
        while index < colorAttribute.count {
            colorAttribute.setXYZ(index, color1.r, color1.g, color1.b)
            if index + 1 < colorAttribute.count {
                colorAttribute.setXYZ(index + 1, color2.r, color2.g, color2.b)
            }
            index += 2
        }
        colorAttribute.needsUpdate = true
        return self
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
