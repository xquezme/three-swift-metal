import AVFoundation
import Foundation
import ThreeCore

/// Loads audio files and decodes them into `AVAudioPCMBuffer` objects.
///
/// The browser Web Audio `AudioBuffer` is replaced by `AVAudioPCMBuffer`, decoded
/// through `AVAudioFile`. Remote files are buffered to a temporary file before
/// decoding because `AVAudioFile` reads from URLs.
///
/// ```js
/// const loader = new THREE.AudioLoader();
/// const audioBuffer = await loader.loadAsync( 'audio/ambient_ocean.ogg' );
/// ```
///
/// ```swift
/// let loader = AudioLoader()
/// let audioBuffer = try await loader.loadAsync("audio/ambient_ocean.wav") as? AVAudioPCMBuffer
/// ```
@MainActor
open class AudioLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading an audio file and decodes it into an `AVAudioPCMBuffer`.
    ///
    /// ```js
    /// loader.load( 'audio/ambient_ocean.ogg', ( audioBuffer ) => console.log( audioBuffer.duration ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("audio/ambient_ocean.wav") { audioBuffer in
    ///     print(audioBuffer.frameLength, audioBuffer.format.sampleRate)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((AVAudioPCMBuffer) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { buffer in callback(buffer) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an audio file asynchronously and returns an `AVAudioPCMBuffer`.
    ///
    /// ```js
    /// const audioBuffer = await loader.loadAsync( 'audio/ambient_ocean.ogg' );
    /// ```
    ///
    /// ```swift
    /// let audioBuffer = try await loader.loadAsync("audio/ambient_ocean.wav") as? AVAudioPCMBuffer
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: AVAudioPCMBuffer?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { buffer in
                    result = buffer
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("AudioLoader: No audio buffer was decoded for \"\(url)\".")
        }
        return result
    }

    private func startLoad(
        _ url: String,
        onLoad: ((AVAudioPCMBuffer) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setPath(path)
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    onError?(LoaderError("AudioLoader: Expected binary audio data for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                do {
                    let buffer = try self.decode(data)
                    onLoad?(buffer)
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }

    private func decode(_ data: Data) throws -> AVAudioPCMBuffer {
        let directory = FileManager.default.temporaryDirectory
        let fileURL = directory.appendingPathComponent("three-audio-\(UUID().uuidString).wav")
        do {
            try data.write(to: fileURL)
        } catch {
            throw LoaderError("AudioLoader: Unable to stage audio data: \(error.localizedDescription)")
        }
        defer {
            try? FileManager.default.removeItem(at: fileURL)
        }

        do {
            let file = try AVAudioFile(forReading: fileURL)
            let frameCount = AVAudioFrameCount(file.length)
            guard
                let buffer = AVAudioPCMBuffer(
                    pcmFormat: file.processingFormat,
                    frameCapacity: max(frameCount, 1),
                )
            else {
                throw LoaderError("AudioLoader: Unable to allocate an audio buffer.")
            }
            if frameCount > 0 {
                try file.read(into: buffer, frameCount: frameCount)
            }
            return buffer
        } catch let error as LoaderError {
            throw error
        } catch {
            throw LoaderError("AudioLoader: Unable to decode audio data: \(error.localizedDescription)")
        }
    }
}
