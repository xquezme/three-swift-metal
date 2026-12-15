import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("AnimationLoader")
struct AnimationLoaderTests {
    @Test("Extending")
    func extending() {
        let object = AnimationLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = AnimationLoader()
        #expect(object.priority == "auto")
        #expect(object.requestHeader.isEmpty)
    }

    @Test("parse clip JSON")
    func parseClipJSON() throws {
        let track = NumberKeyframeTrack(".position[x]", [0, 1], [0, 5])
        let clip = AnimationClip("Move", 1, [track])
        clip.uuid = "clip-uuid"
        let json = clip.toJSON()

        let loader = AnimationLoader()
        let clips = try loader.parse([json])
        #expect(clips.count == 1)
        #expect(clips[0].name == "Move")
        #expect(clips[0].duration == 1)
        #expect(clips[0].uuid == "clip-uuid")
        #expect(clips[0].tracks.count == 1)
        #expect(clips[0].tracks[0].name == ".position[x]")
        #expect(clips[0].tracks[0].times == [0, 1])
        #expect((clips[0].tracks[0] as? NumberKeyframeTrack)?.values == [0, 5])
    }

    @Test("load clip JSON")
    func loadClipJSON() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
        let clip = AnimationClip("Action", 1, [track])
        let data = try JSONSerialization.data(withJSONObject: [clip.toJSON()])
        let url = try writeTemporaryFile(name: "animation.json", data: data, in: directory)

        let loader = AnimationLoader()
        let clips = try await loader.loadAsync(url.path) as? [AnimationClip]
        #expect(clips?.count == 1)
        #expect(clips?[0].name == "Action")
        #expect(clips?[0].tracks.count == 1)
        #expect((clips?[0].tracks[0] as? VectorKeyframeTrack)?.values == [0, 0, 0, 1, 2, 3])
    }

    @Test("load callback")
    func loadCallback() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let clip = AnimationClip("Callback", 1, [NumberKeyframeTrack(".scale", [0, 1], [1, 2])])
        let data = try JSONSerialization.data(withJSONObject: [clip.toJSON()])
        let url = try writeTemporaryFile(name: "callback.json", data: data, in: directory)

        let loader = AnimationLoader()
        let clips = try await awaitLoaderCallback {
            (onLoad: @escaping ([AnimationClip]) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(url.path, onLoad, nil, onError)
        }
        #expect(clips.count == 1)
        #expect(clips[0].name == "Callback")
    }

    @Test("load error")
    func loadError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "broken.json", data: Data("not json".utf8), in: directory)

        let loader = AnimationLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(url.path)
        }
    }
}
