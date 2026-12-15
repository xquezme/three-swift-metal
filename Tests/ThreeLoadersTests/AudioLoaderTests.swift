import AVFoundation
import Foundation
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("AudioLoader")
struct AudioLoaderTests {
    @Test("Extending")
    func extending() {
        let object = AudioLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = AudioLoader()
        #expect(object.priority == "auto")
        #expect(object.path == "")
    }

    @Test("load wav")
    func loadWAV() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTestWAV(name: "sound.wav", in: directory, frameCount: 8)

        let loader = AudioLoader()
        let buffer = try await loader.loadAsync(url.path) as? AVAudioPCMBuffer
        #expect(buffer != nil)
        #expect(buffer?.frameLength == 8)
        #expect(buffer?.format.channelCount == 1)
    }

    @Test("load callback and error")
    func loadCallbackAndError() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let wav = try writeTestWAV(name: "callback.wav", in: directory, frameCount: 4)

        let loader = AudioLoader()
        let buffer = try await awaitLoaderCallback {
            (onLoad: @escaping (AVAudioPCMBuffer) -> Void, onError: @escaping (Error) -> Void) in
            loader.load(wav.path, onLoad, nil, onError)
        }
        #expect(buffer.frameLength == 4)

        let bad = try writeTemporaryFile(name: "broken.wav", data: Data("not audio".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(bad.path)
        }
    }
}
