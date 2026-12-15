import Testing
import ThreeCore
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("RoomEnvironment")
struct RoomEnvironmentTests {
    @Test("Builds the room scene")
    func buildsRoom() {
        let environment = RoomEnvironment()
        #expect(environment.name == "RoomEnvironment")
        #expect(environment.position.y == -3.5)
        var meshes = 0
        environment.traverse { object in
            if object is Mesh { meshes += 1 }
        }
        #expect(meshes == 8)
        environment.dispose()
    }
}
