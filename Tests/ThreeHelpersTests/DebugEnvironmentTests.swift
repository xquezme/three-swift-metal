import Testing
import ThreeCore
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("DebugEnvironment")
struct DebugEnvironmentTests {
    @Test("Builds the debug room scene")
    func buildsDebugRoom() {
        let environment = DebugEnvironment()
        var meshes = 0
        environment.traverse { object in
            if object is Mesh { meshes += 1 }
        }
        #expect(meshes == 4)
        environment.dispose()
    }
}
