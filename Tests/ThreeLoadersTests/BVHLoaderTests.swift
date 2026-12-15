import Testing
import ThreeAnimation
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeObjects

@MainActor
@Suite("BVHLoader")
struct BVHLoaderTests {
    private let sample = """
        HIERARCHY
        ROOT Hip
        {
            OFFSET 0 0 0
            CHANNELS 6 Xposition Yposition Zposition Zrotation Xrotation Yrotation
            JOINT Spine
            {
                OFFSET 0 1 0
                CHANNELS 3 Zrotation Xrotation Yrotation
                End Site
                {
                    OFFSET 0 1 0
                }
            }
        }
        MOTION
        Frames: 2
        Frame Time: 0.5
        0 0 0 0 0 0 0 0 0
        0 1 0 0 0 0 0 0 90
        """

    @Test("Parses bones and animation tracks")
    func parsesBVH() {
        let loader = BVHLoader()
        #expect(loader.animateBonePositions)
        #expect(loader.animateBoneRotations)
        let result = loader.parse(sample)
        #expect(result.skeleton.bones.count == 3)
        #expect(result.skeleton.bones[0].name == "Hip")
        #expect(result.skeleton.bones[1].name == "Spine")
        #expect(result.skeleton.bones[1].parent === result.skeleton.bones[0])
        #expect(result.skeleton.bones[1].position.y == 1)
        #expect(result.skeleton.bones[2].name == "ENDSITE")
        #expect(result.clip.name == "animation")
        #expect(result.clip.tracks.count == 4)
        let positionTrack = result.clip.tracks.first { $0.name == "Hip.position" } as? VectorKeyframeTrack
        #expect(positionTrack?.times == [0, 0.5])
        #expect(positionTrack?.values == [0, 0, 0, 0, 1, 0])
        let rotationTrack = result.clip.tracks.first { $0.name == "Spine.quaternion" } as? QuaternionKeyframeTrack
        #expect(rotationTrack?.times.count == 2)
        #expect(abs((rotationTrack?.values[7] ?? 0)) > 0.7)
    }

    @Test("Honors animation channel flags")
    func channelFlags() {
        let loader = BVHLoader()
        loader.animateBonePositions = false
        loader.animateBoneRotations = true
        let result = loader.parse(sample)
        #expect(result.clip.tracks.count == 2)
        #expect(result.clip.tracks.allSatisfy { $0.name.hasSuffix(".quaternion") })
        loader.animateBonePositions = true
        loader.animateBoneRotations = false
        let positionsOnly = loader.parse(sample)
        #expect(positionsOnly.clip.tracks.count == 2)
        #expect(positionsOnly.clip.tracks.allSatisfy { $0.name.hasSuffix(".position") })
    }
}
