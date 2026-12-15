import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// A hierarchy of bones used to animate a `SkinnedMesh`.
///
/// ```js
/// const bones = [];
/// const shoulder = new THREE.Bone();
/// const elbow = new THREE.Bone();
/// shoulder.add( elbow );
/// shoulder.position.y = -5;
/// elbow.position.y = 0;
/// bones.push( shoulder, elbow );
/// const armSkeleton = new THREE.Skeleton( bones );
/// ```
///
/// ```swift
/// var bones: [Bone] = []
/// let shoulder = Bone()
/// let elbow = Bone()
/// shoulder.add(elbow)
/// shoulder.position.y = -5
/// elbow.position.y = 0
/// bones.append(contentsOf: [shoulder, elbow])
/// let armSkeleton = Skeleton(bones)
/// ```
@MainActor
open class Skeleton {
    /// The UUID of the skeleton.
    public var uuid: String

    /// The bones defining the skeleton.
    public var bones: [Bone]

    /// The inverse bind matrices of the bones.
    public var boneInverses: [Matrix4]

    /// Flattened bone matrices uploaded to the GPU.
    public var boneMatrices: [CGFloat]

    /// Flattened bone matrices from the previous frame.
    public var previousBoneMatrices: [CGFloat]?

    /// A texture holding the bone matrices for vertex skinning.
    public var boneTexture: DataTexture?

    /// A texture holding the previous frame's bone matrices.
    public var previousBoneTexture: DataTexture?

    /// Creates a skeleton from the given bones and optional inverse bind matrices.
    public init(_ bones: [Bone] = [], _ boneInverses: [Matrix4] = []) {
        uuid = MathUtils.generateUUID()
        self.bones = bones
        self.boneInverses = boneInverses
        boneMatrices = []
        previousBoneMatrices = nil
        boneTexture = nil
        previousBoneTexture = nil
        initSkeleton()
    }

    private func initSkeleton() {
        boneMatrices = [CGFloat](repeating: 0, count: bones.count * 16)
        if boneInverses.isEmpty {
            calculateInverses()
        } else if bones.count != boneInverses.count {
            boneInverses = (0..<bones.count).map { _ in Matrix4() }
        }
    }

    /// Recomputes the inverse bind matrices from the current bone world matrices.
    public func calculateInverses() {
        boneInverses = []
        for bone in bones {
            var inverse = Matrix4()
            inverse.copy(bone.matrixWorld)
            inverse.invert()
            boneInverses.append(inverse)
        }
    }

    /// Resets the skeleton to the bind pose.
    public func pose() {
        for (index, bone) in bones.enumerated() {
            bone.matrixWorld.copy(boneInverses[index])
            bone.matrixWorld.invert()
        }
        for bone in bones {
            if let parent = bone.parent, parent is Bone {
                bone.matrix.copy(parent.matrixWorld)
                bone.matrix.invert()
                bone.matrix.multiply(bone.matrixWorld)
            } else {
                bone.matrix.copy(bone.matrixWorld)
            }
            var position = bone.position
            var quaternion = bone.quaternion
            var scale = bone.scale
            bone.matrix.decompose(&position, &quaternion, &scale)
            bone.position = position
            bone.quaternion = quaternion
            bone.scale = scale
        }
    }

    /// Flattens the current bone transforms into `boneMatrices`.
    public func update() {
        var offsetMatrix = Matrix4()
        for (index, bone) in bones.enumerated() {
            let matrix = bone.matrixWorld
            offsetMatrix.multiplyMatrices(matrix, boneInverses[index])
            offsetMatrix.toArray(&boneMatrices, index * 16)
        }
        boneTexture?.needsUpdate = true
    }

    /// Returns a new skeleton with copied bones and inverse bind matrices.
    public func clone() -> Skeleton {
        Skeleton(bones, boneInverses)
    }

    /// Creates a data texture for passing bone matrices to a shader.
    @discardableResult
    public func computeBoneTexture() -> Self {
        var size = CGFloat(bones.count * 4).squareRoot()
        size = (size / 4).rounded(.up) * 4
        size = max(size, 4)
        let dimension = Int(size)
        let matrices = TypedArray(
            [CGFloat](repeating: 0, count: dimension * dimension * 4),
            kind: .float32,
        )
        for index in 0..<min(boneMatrices.count, matrices.length) {
            matrices[index] = boneMatrices[index]
        }
        let texture = DataTexture(matrices, dimension, dimension, RGBAFormat, FloatType)
        texture.needsUpdate = true
        boneMatrices = matrices.toArray()
        boneTexture = texture
        return self
    }

    /// Returns the first bone with the given name.
    public func getBoneByName(_ name: String) -> Bone? {
        bones.first { $0.name == name }
    }

    /// Releases the skeleton's bone textures.
    public func dispose() {
        if let boneTexture {
            boneTexture.dispose()
            self.boneTexture = nil
        }
        if let previousBoneTexture {
            previousBoneTexture.dispose()
            self.previousBoneTexture = nil
        }
    }

    /// Restores skeleton values from serialized JSON and a bone lookup table.
    @discardableResult
    public func fromJSON(_ json: [String: Any], _ bones: [String: Bone]) -> Self {
        if let value = json["uuid"] as? String { uuid = value }
        self.bones = []
        boneInverses = []
        if let boneUUIDs = json["bones"] as? [String],
            let inverses = json["boneInverses"] as? [[Any]]
        {
            for (index, boneUUID) in boneUUIDs.enumerated() {
                let bone = bones[boneUUID] ?? Bone()
                self.bones.append(bone)
                var matrix = Matrix4()
                if index < inverses.count {
                    let values = inverses[index].compactMap { ($0 as? NSNumber).map { CGFloat($0.doubleValue) } }
                    matrix.fromArray(values)
                }
                boneInverses.append(matrix)
            }
        }
        initSkeleton()
        return self
    }

    /// Serializes the skeleton into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        [
            "metadata": [
                "version": 4.7,
                "type": "Skeleton",
                "generator": "Skeleton.toJSON",
            ] as [String: Any],
            "uuid": uuid,
            "bones": bones.map { $0.uuid },
            "boneInverses": boneInverses.map { $0.toArray() },
        ]
    }
}
