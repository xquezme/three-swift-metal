import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Loads BVH skeleton and animation files.
///
/// ```js
/// const loader = new BVHLoader();
/// const result = await loader.loadAsync( 'models/bvh/pirouette.bvh' );
/// ```
///
/// ```swift
/// let loader = BVHLoader()
/// let result = try await loader.loadAsync("models/bvh/pirouette.bvh") as? BVHLoader.Result
/// ```
@MainActor
open class BVHLoader: Loader {
    /// Whether to animate bone positions. Defaults to `true`.
    public var animateBonePositions = true

    /// Whether to animate bone rotations. Defaults to `true`.
    public var animateBoneRotations = true

    /// The skeleton and animation clip parsed from a BVH file.
    @ThreeMemberwiseInit
    public struct Result {
        /// The parsed skeleton.
        public let skeleton: Skeleton
        /// The parsed animation clip.
        public let clip: AnimationClip
    }

    private enum BVHNodeType {
        case root
        case joint
        case endSite
    }

    private final class BVHNode {
        var name: String
        var type: BVHNodeType
        var offset = Vector3()
        var channels: [String] = []
        var children: [BVHNode] = []
        var frames: [BVHFrame] = []

        init(name: String, type: BVHNodeType) {
            self.name = name
            self.type = type
        }
    }

    private struct BVHFrame {
        let time: CGFloat
        let position: Vector3
        let rotation: Quaternion
    }

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public func load(
        _ url: String,
        _ onLoad: ((Result) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("text")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                let text: String?
                if let value = payload as? String {
                    text = value
                } else if let data = payload as? Data {
                    text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
                } else {
                    text = nil
                }
                guard let text else {
                    let error = LoaderError("BVHLoader: Expected text data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                onLoad?(self.parse(text))
            },
            onProgress,
            onError,
        )
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onResult: ((Result) -> Void)? = onLoad.map { handler in { result in handler(result) } }
        load(url, onResult, onProgress, onError)
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Result?
        var thrown: Error?
        var finished = false
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("text")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            fileLoader.load(
                url,
                { payload in
                    let text: String?
                    if let value = payload as? String {
                        text = value
                    } else if let data = payload as? Data {
                        text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
                    } else {
                        text = nil
                    }
                    if let text {
                        result = self.parse(text)
                    } else {
                        thrown = LoaderError("BVHLoader: Expected text data for \"\(url)\".")
                    }
                    finished = true
                    continuation.resume()
                },
                onProgress,
                { error in
                    thrown = error
                    finished = true
                    continuation.resume()
                },
            )
        }
        if let thrown { throw thrown }
        guard finished, let result else {
            throw LoaderError("BVHLoader: No result was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses BVH text into a skeleton and animation clip.
    public func parse(_ text: String) -> Result {
        let lines = text.components(separatedBy: CharacterSet.newlines)
        var lineIndex = 0
        func nextLine() -> String {
            while lineIndex < lines.count {
                let line = lines[lineIndex].trimmingCharacters(in: .whitespacesAndNewlines)
                lineIndex += 1
                if !line.isEmpty {
                    return line
                }
            }
            return ""
        }
        func tokens(_ line: String) -> [String] {
            line.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)
        }

        func readFrameData(_ data: inout [String], _ frameTime: CGFloat, _ bone: BVHNode) {
            if bone.type == .endSite { return }
            var position = Vector3()
            var rotation = Quaternion()
            let vx = Vector3(1, 0, 0)
            let vy = Vector3(0, 1, 0)
            let vz = Vector3(0, 0, 1)
            var quaternion = Quaternion()
            for channel in bone.channels {
                let value = data.isEmpty ? "" : data.removeFirst().trimmingCharacters(in: .whitespaces)
                let number = CGFloat(Double(value) ?? 0)
                switch channel {
                case "Xposition":
                    position.x = number
                case "Yposition":
                    position.y = number
                case "Zposition":
                    position.z = number
                case "Xrotation":
                    quaternion.setFromAxisAngle(vx, number * CGFloat.pi / 180)
                    rotation.multiply(quaternion)
                case "Yrotation":
                    quaternion.setFromAxisAngle(vy, number * CGFloat.pi / 180)
                    rotation.multiply(quaternion)
                case "Zrotation":
                    quaternion.setFromAxisAngle(vz, number * CGFloat.pi / 180)
                    rotation.multiply(quaternion)
                default:
                    ThreeCore.warn("THREE.BVHLoader: Invalid channel type.")
                }
            }
            bone.frames.append(BVHFrame(time: frameTime, position: position, rotation: rotation))
            for child in bone.children {
                readFrameData(&data, frameTime, child)
            }
        }

        func readNode(_ firstLine: String, _ list: inout [BVHNode]) -> BVHNode {
            let parts = tokens(firstLine)
            let type: BVHNodeType
            let name: String
            if parts.count >= 2 && parts[0].uppercased() == "END" && parts[1].uppercased() == "SITE" {
                type = .endSite
                name = "ENDSITE"
            } else {
                type = parts.first?.uppercased() == "ROOT" ? .root : .joint
                name = parts.count > 1 ? parts[1] : ""
            }
            let node = BVHNode(name: name, type: type)
            list.append(node)
            if nextLine() != "{" {
                ThreeCore.error("THREE.BVHLoader: Expected opening { after type & name")
            }
            let offsetParts = tokens(nextLine())
            if offsetParts.first != "OFFSET" {
                ThreeCore.error("THREE.BVHLoader: Expected OFFSET but got: \(offsetParts.first ?? "")")
            }
            if offsetParts.count != 4 {
                ThreeCore.error("THREE.BVHLoader: Invalid number of values for OFFSET.")
            }
            let offset = Vector3(
                offsetParts.count > 1 ? CGFloat(offsetParts[1]) ?? 0 : 0,
                offsetParts.count > 2 ? CGFloat(offsetParts[2]) ?? 0 : 0,
                offsetParts.count > 3 ? CGFloat(offsetParts[3]) ?? 0 : 0,
            )
            node.offset = offset
            if type != .endSite {
                let channelParts = tokens(nextLine())
                if channelParts.first != "CHANNELS" {
                    ThreeCore.error("THREE.BVHLoader: Expected CHANNELS definition.")
                }
                let numChannels = Int(channelParts.count > 1 ? channelParts[1] : "0") ?? 0
                if channelParts.count > 2 {
                    node.channels = Array(channelParts[2..<min(channelParts.count, 2 + numChannels)])
                }
            }
            while true {
                let line = nextLine()
                if line == "}" || line.isEmpty {
                    return node
                }
                node.children.append(readNode(line, &list))
            }
        }

        if nextLine() != "HIERARCHY" {
            ThreeCore.error("THREE.BVHLoader: HIERARCHY expected.")
        }
        var nodes: [BVHNode] = []
        let rootLine = nextLine()
        let rootNode = readNode(rootLine, &nodes)
        if nextLine() != "MOTION" {
            ThreeCore.error("THREE.BVHLoader: MOTION expected.")
        }
        let frameParts = tokens(nextLine())
        let numFrames = Int(frameParts.count > 1 ? frameParts[1] : "0") ?? 0
        let timeParts = tokens(nextLine())
        let frameTime = CGFloat(timeParts.count > 2 ? timeParts[2] : "0") ?? 0
        for i in 0..<numFrames {
            var data = tokens(nextLine())
            readFrameData(&data, CGFloat(i) * frameTime, rootNode)
        }

        var boneList: [Bone] = []
        func toBone(_ source: BVHNode) -> Bone {
            let bone = Bone()
            boneList.append(bone)
            bone.position.add(source.offset)
            bone.name = source.name
            if source.type != .endSite {
                for child in source.children {
                    bone.add(toBone(child))
                }
            }
            return bone
        }
        _ = toBone(rootNode)

        var tracks: [KeyframeTrack] = []
        for node in nodes where node.type != .endSite {
            var times: [CGFloat] = []
            var positions: [CGFloat] = []
            var rotations: [CGFloat] = []
            for frame in node.frames {
                times.append(frame.time)
                positions.append(contentsOf: [
                    frame.position.x + node.offset.x,
                    frame.position.y + node.offset.y,
                    frame.position.z + node.offset.z,
                ])
                rotations.append(contentsOf: [
                    frame.rotation.x,
                    frame.rotation.y,
                    frame.rotation.z,
                    frame.rotation.w,
                ])
            }
            if animateBonePositions {
                tracks.append(VectorKeyframeTrack(node.name + ".position", times, positions))
            }
            if animateBoneRotations {
                tracks.append(QuaternionKeyframeTrack(node.name + ".quaternion", times, rotations))
            }
        }
        let clip = AnimationClip("animation", -1, tracks)
        return Result(skeleton: Skeleton(boneList), clip: clip)
    }

    open override func parse(_ data: Any) -> Any? {
        if let text = data as? String {
            return parse(text)
        }
        if let data = data as? Data {
            return parse(LoaderUtils.decodeText(data, "text/plain; charset=utf-8"))
        }
        return nil
    }
}
