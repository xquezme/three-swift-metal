import Foundation
import ThreeCore
import ThreeMath

/// An object that takes its position from the scene hierarchy but uses its local rotation as world rotation.
///
/// ```js
/// const gyroscope = new Gyroscope();
/// parent.add( gyroscope );
/// ```
///
/// ```swift
/// let gyroscope = Gyroscope()
/// parent.add(gyroscope)
/// ```
@MainActor
public final class Gyroscope: Object3D {
    public required init() {
        super.init()
        type = "Gyroscope"
    }

    public override func updateMatrixWorld(_ force: Bool = false) {
        if matrixAutoUpdate {
            updateMatrix()
        }
        var needsForce = force
        if matrixWorldNeedsUpdate || needsForce {
            if let parent {
                matrixWorld.multiplyMatrices(parent.matrixWorld, matrix)
                var translationWorld = Vector3()
                var quaternionWorld = Quaternion()
                var scaleWorld = Vector3()
                matrixWorld.decompose(&translationWorld, &quaternionWorld, &scaleWorld)
                var translationObject = Vector3()
                var quaternionObject = Quaternion()
                var scaleObject = Vector3()
                matrix.decompose(&translationObject, &quaternionObject, &scaleObject)
                matrixWorld.compose(translationWorld, quaternionObject, scaleWorld)
            } else {
                matrixWorld.copy(matrix)
            }
            matrixWorldNeedsUpdate = false
            needsForce = true
        }
        for child in children {
            child.updateMatrixWorld(needsForce)
        }
    }
}
