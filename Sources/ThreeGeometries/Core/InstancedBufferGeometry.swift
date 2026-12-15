import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// An instanced version of a geometry.
///
/// ```js
/// const geometry = new THREE.InstancedBufferGeometry();
/// geometry.copy( new THREE.BoxGeometry( 1, 1, 1 ) );
/// geometry.instanceCount = 10;
/// ```
///
/// ```swift
/// let geometry = InstancedBufferGeometry()
/// geometry.copy(BoxGeometry(1, 1, 1))
/// geometry.instanceCount = 10
/// ```
@MainActor
@ThreeFlag("isInstancedBufferGeometry")
open class InstancedBufferGeometry: BufferGeometry {
    /// The instance count. The default is infinity.
    public var instanceCount: CGFloat = .infinity

    public override init() {
        super.init()
        type = "InstancedBufferGeometry"
    }

    /// Copies the values of the given geometry to this instance.
    @discardableResult
    public override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? InstancedBufferGeometry {
            instanceCount = source.instanceCount
        }
        return self
    }

    /// Returns a new instanced geometry with copied values from this instance.
    public override func clone() -> InstancedBufferGeometry {
        let cloned = InstancedBufferGeometry()
        return cloned.copy(self)
    }

    /// Serializes the geometry into a JSON-compatible dictionary.
    public override func toJSON() -> [String: Any] {
        var data = super.toJSON()
        data["instanceCount"] = instanceCount
        data["isInstancedBufferGeometry"] = true
        return data
    }
}
