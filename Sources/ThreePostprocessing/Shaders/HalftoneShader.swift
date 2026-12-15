import CoreGraphics
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeRenderMetal
import ThreeTextures

enum HalftoneShaderSource {
    static let defaultFragmentShader = makeFragmentShader()

    static func makeFragmentShader() -> String {
        var generator = HalftoneGenerator()
        return generator.build()
    }
}

private struct HalftoneGenerator {
    private var lines: [String] = []
    private var counter = 0

    private static let pi = "3.14159265"
    private static let pi2 = "6.28318531"
    private static let sqrt2MinusOne = "0.41421356"
    private static let sqrt2HalfMinusOne = "0.20710678"

    init() {
        lines = [
            """
            uniform sampler2D tDiffuse;
            uniform float radius;
            uniform float rotateR;
            uniform float rotateG;
            uniform float rotateB;
            uniform float scatter;
            uniform float width;
            uniform float height;
            uniform int shape;
            uniform bool disable;
            uniform float blending;
            uniform int blendingMode;
            varying vec2 vUV;
            uniform bool greyscale;
            void main() {
                vec4 colour = texture2D(tDiffuse, vUV);
            """
        ]
        lines.append("    if (!disable) {")
    }

    private mutating func next(_ prefix: String) -> String {
        counter += 1
        return "\(prefix)\(counter)"
    }

    private mutating func emit(_ text: String, indent: String = "        ") {
        lines.append(indent + text)
    }

    mutating func build() -> String {
        emit("vec2 p = vec2(vUV.x * width, vUV.y * height);")
        emit("float aa = 1.25;")
        emit("if (radius < 2.5) {")
        emit("    aa = radius * 0.5;", indent: "            ")
        emit("}")

        var results: [String] = []
        let channels: [(angle: String, component: String, suffix: String)] = [
            ("rotateR", "r", "R"),
            ("rotateG", "g", "G"),
            ("rotateB", "b", "B"),
        ]
        for channel in channels {
            let cell = emitReferenceCell(angle: channel.angle, suffix: channel.suffix)
            let res = emitDotColour(cell: cell, channel: channel, p: "p", aa: "aa")
            results.append(res)
        }
        let red = results[0]
        let green = results[1]
        let blue = results[2]
        let redOut = next("blendedR")
        emitBlendColour(output: redOut, a: red, b: "colour.r", t: "blending")
        let greenOut = next("blendedG")
        emitBlendColour(output: greenOut, a: green, b: "colour.g", t: "blending")
        let blueOut = next("blendedB")
        emitBlendColour(output: blueOut, a: blue, b: "colour.b", t: "blending")
        emit("float finalR = \(redOut);")
        emit("float finalG = \(greenOut);")
        emit("float finalB = \(blueOut);")
        emit("if (greyscale) {")
        emit("    float gray = (finalR + finalB + finalG) / 3.0;", indent: "            ")
        emit("    finalR = gray;", indent: "            ")
        emit("    finalG = gray;", indent: "            ")
        emit("    finalB = gray;", indent: "            ")
        emit("}")
        emit("gl_FragColor = vec4(finalR, finalG, finalB, 1.0);")
        emit("} else {")
        emit("    gl_FragColor = colour;", indent: "        ")
        emit("}")
        emit("}", indent: "    ")
        return lines.joined(separator: "\n")
    }

    private mutating func emitReferenceCell(angle: String, suffix: String) -> CellNames {
        let nX = next("nX")
        let nY = next("nY")
        emit("float \(nX) = cos(\(angle));")
        emit("float \(nY) = sin(\(angle));")
        let threshold = next("threshold")
        emit("float \(threshold) = radius * 0.5;")
        let dotNormal = next("dotNormal")
        emit("float \(dotNormal) = \(nX) * p.x + \(nY) * p.y;")
        let dotLine = next("dotLine")
        emit("float \(dotLine) = -\(nY) * p.x + \(nX) * p.y;")
        let offsetX = next("offsetX")
        let offsetY = next("offsetY")
        emit("float \(offsetX) = \(nX) * \(dotNormal);")
        emit("float \(offsetY) = \(nY) * \(dotNormal);")
        let offsetNormal = next("offsetNormal")
        emit("float \(offsetNormal) = mod(sqrt(\(offsetX) * \(offsetX) + \(offsetY) * \(offsetY)), radius);")
        let normalDir = next("normalDir")
        emit("float \(normalDir) = -1.0;")
        emit("if (\(dotNormal) < 0.0) {")
        emit("    \(normalDir) = 1.0;", indent: "            ")
        emit("}")
        let normalMag = next("normalMag")
        emit("float \(normalMag) = radius - \(offsetNormal);")
        emit("if (\(offsetNormal) < \(threshold)) {")
        emit("    \(normalMag) = -\(offsetNormal);", indent: "            ")
        emit("}")
        let normalScale = next("normalScale")
        emit("float \(normalScale) = \(normalMag) * \(normalDir);")

        let dx = next("lineDx")
        let dy = next("lineDy")
        emit("float \(dx) = (p.x - \(offsetX));")
        emit("float \(dy) = (p.y - \(offsetY));")
        let offsetLine = next("offsetLine")
        emit("float \(offsetLine) = mod(sqrt(\(dx) * \(dx) + \(dy) * \(dy)), radius);")
        let lineDir = next("lineDir")
        emit("float \(lineDir) = -1.0;")
        emit("if (\(dotLine) < 0.0) {")
        emit("    \(lineDir) = 1.0;", indent: "            ")
        emit("}")
        let lineMag = next("lineMag")
        emit("float \(lineMag) = radius - \(offsetLine);")
        emit("if (\(offsetLine) < \(threshold)) {")
        emit("    \(lineMag) = -\(offsetLine);", indent: "            ")
        emit("}")
        let lineScale = next("lineScale")
        emit("float \(lineScale) = \(lineMag) * \(lineDir);")

        let p1 = next("cellP1_\(suffix)_")
        let p1x = next("p1x")
        let p1y = next("p1y")
        emit("float \(p1x) = p.x - \(nX) * \(normalScale) + \(nY) * \(lineScale);")
        emit("float \(p1y) = p.y - \(nY) * \(normalScale) - \(nX) * \(lineScale);")
        emit("vec2 \(p1) = vec2(\(p1x), \(p1y));")

        emit("if (scatter != 0.0) {")
        let offMag = next("offMag")
        emit("float \(offMag) = scatter * \(threshold) * 0.5;", indent: "            ")
        let offAngle = next("offAngle")
        emit(
            "float \(offAngle) = fract(sin(mod(dot(vec2(floor(\(p1).x), floor(\(p1).y)), vec2(12.9898, 78.233)), \(Self.pi))) * 43758.5453) * \(Self.pi2);",
            indent: "            ",
        )
        emit(
            "\(p1) = vec2(\(p1).x + cos(\(offAngle)) * \(offMag), \(p1).y + sin(\(offAngle)) * \(offMag));",
            indent: "            ",
        )
        emit("}")

        let normalStepSel = next("normalStepSel")
        emit("float \(normalStepSel) = -radius;")
        emit("if (\(offsetNormal) < \(threshold)) {")
        emit("    \(normalStepSel) = radius;", indent: "            ")
        emit("}")
        let normalStep = next("normalStep")
        emit("float \(normalStep) = \(normalDir) * \(normalStepSel);")
        let lineStepSel = next("lineStepSel")
        emit("float \(lineStepSel) = -radius;")
        emit("if (\(offsetLine) < \(threshold)) {")
        emit("    \(lineStepSel) = radius;", indent: "            ")
        emit("}")
        let lineStep = next("lineStep")
        emit("float \(lineStep) = \(lineDir) * \(lineStepSel);")

        let p2 = next("cellP2_\(suffix)_")
        emit("vec2 \(p2) = vec2(\(p1).x - \(nX) * \(normalStep), \(p1).y - \(nY) * \(normalStep));")
        let p3 = next("cellP3_\(suffix)_")
        emit("vec2 \(p3) = vec2(\(p1).x + \(nY) * \(lineStep), \(p1).y - \(nX) * \(lineStep));")
        let p4 = next("cellP4_\(suffix)_")
        emit(
            "vec2 \(p4) = vec2(\(p1).x - \(nX) * \(normalStep) + \(nY) * \(lineStep), \(p1).y - \(nY) * \(normalStep) - \(nX) * \(lineStep));"
        )
        return CellNames(
            normalX: nX,
            normalY: nY,
            p1: p1,
            p2: p2,
            p3: p3,
            p4: p4,
            angle: angle,
        )
    }

    private struct CellNames {
        let normalX: String
        let normalY: String
        let p1: String
        let p2: String
        let p3: String
        let p4: String
        let angle: String
    }

    private mutating func emitSample(point: String, component: String) -> String {
        let sum = next("sampleSum")
        emit("float \(sum) = texture2D(tDiffuse, vec2(\(point).x / width, \(point).y / height)).\(component);")
        let base = next("sampleBase")
        let floorX = next("sampleFloorX")
        let floorY = next("sampleFloorY")
        emit("float \(floorX) = floor(\(point).x);")
        emit("float \(floorY) = floor(\(point).y);")
        emit(
            "float \(base) = fract(sin(mod(dot(vec2(\(floorX), \(floorY)), vec2(12.9898, 78.233)), \(Self.pi))) * 43758.5453) * \(Self.pi2);"
        )
        let step = next("sampleStep")
        emit("float \(step) = \(Self.pi2) / 8.0;")
        let dist = next("sampleDist")
        emit("float \(dist) = radius * 0.66;")
        for index in 0..<8 {
            let r = next("sampleR")
            emit("float \(r) = \(base) + \(step) * \(CGFloat(index));")
            let coord = next("sampleCoord")
            emit("vec2 \(coord) = vec2(\(point).x + cos(\(r)) * \(dist), \(point).y + sin(\(r)) * \(dist));")
            emit("\(sum) = \(sum) + texture2D(tDiffuse, vec2(\(coord).x / width, \(coord).y / height)).\(component);")
        }
        let result = next("sampleValue")
        emit("float \(result) = \(sum) / 9.0;")
        return result
    }

    private mutating func emitDistanceToDotRadius(
        channelSample: String,
        cellPoint: String,
        cell: CellNames,
        channelComponent: String,
    ) -> String {
        let rad = next("rad")
        emit("float \(rad) = \(channelSample);")
        let dist = next("dist")
        let dx = next("distDx")
        let dy = next("distDy")
        emit("float \(dx) = \(cellPoint).x - p.x;")
        emit("float \(dy) = \(cellPoint).y - p.y;")
        emit("float \(dist) = sqrt(\(dx) * \(dx) + \(dy) * \(dy));")
        emit("if (shape == 1) {")
        emit("    \(rad) = pow(abs(\(rad)), 1.125) * radius;", indent: "            ")
        emit("} else if (shape == 2) {")
        emit("    \(rad) = pow(abs(\(rad)), 1.125) * radius;", indent: "            ")
        emit("    if (\(dist) != 0.0) {", indent: "            ")
        let dotP = next("dotP")
        emit(
            "        float \(dotP) = abs((p.x - \(cellPoint).x) / \(dist) * \(cell.normalX) + (p.y - \(cellPoint).y) / \(dist) * \(cell.normalY));",
            indent: "            ",
        )
        emit(
            "        \(dist) = (\(dist) * (1.0 - \(Self.sqrt2HalfMinusOne))) + \(dotP) * \(dist) * \(Self.sqrt2MinusOne);",
            indent: "            ",
        )
        emit("    }", indent: "            ")
        emit("} else if (shape == 3) {")
        emit("    \(rad) = pow(abs(\(rad)), 1.5) * radius;", indent: "            ")
        let lineDot = next("lineDot")
        emit(
            "    float \(lineDot) = (p.x - \(cellPoint).x) * \(cell.normalX) + (p.y - \(cellPoint).y) * \(cell.normalY);",
            indent: "            ",
        )
        emit(
            "    \(dist) = sqrt(\(cell.normalX) * \(lineDot) * \(cell.normalX) * \(lineDot) + \(cell.normalY) * \(lineDot) * \(cell.normalY) * \(lineDot));",
            indent: "            ",
        )
        emit("} else if (shape == 4) {")
        emit("    \(rad) = pow(abs(\(rad)), 1.4);", indent: "            ")
        emit(
            "    float theta = atan(p.y - \(cellPoint).y, p.x - \(cellPoint).x) - \(cell.angle);",
            indent: "            ",
        )
        emit("    float sinT = abs(sin(theta));", indent: "            ")
        emit("    float cosT = abs(cos(theta));", indent: "            ")
        emit("    float term = \(rad) - cosT * \(rad);", indent: "            ")
        emit("    if (sinT > cosT) {", indent: "            ")
        emit("        term = \(rad) - sinT * \(rad);", indent: "            ")
        emit("    }", indent: "            ")
        emit("    \(rad) = radius * (\(rad) + term);", indent: "            ")
        emit("} else if (shape == 5) {")
        emit("    \(rad) = pow(abs(\(rad)), 1.4);", indent: "            ")
        emit(
            "    float theta = atan(p.y - \(cellPoint).y, p.x - \(cellPoint).x) - \(cell.angle) - 0.78539816;",
            indent: "            ",
        )
        emit("    float sinT = abs(sin(theta));", indent: "            ")
        emit("    float cosT = abs(cos(theta));", indent: "            ")
        emit("    float term = \(rad) - cosT * \(rad);", indent: "            ")
        emit("    if (sinT > cosT) {", indent: "            ")
        emit("        term = \(rad) - sinT * \(rad);", indent: "            ")
        emit("    }", indent: "            ")
        emit("    \(rad) = radius * (\(rad) + term);", indent: "            ")
        emit("}")
        let result = next("dotDistance")
        emit("float \(result) = \(rad) - \(dist);")
        return result
    }

    private mutating func emitDotColour(
        cell: CellNames,
        channel: (angle: String, component: String, suffix: String),
        p: String,
        aa: String,
    ) -> String {
        let s1 = emitSample(point: cell.p1, component: channel.component)
        let s2 = emitSample(point: cell.p2, component: channel.component)
        let s3 = emitSample(point: cell.p3, component: channel.component)
        let s4 = emitSample(point: cell.p4, component: channel.component)
        let d1 = emitDistanceToDotRadius(
            channelSample: s1,
            cellPoint: cell.p1,
            cell: cell,
            channelComponent: channel.component,
        )
        let d2 = emitDistanceToDotRadius(
            channelSample: s2,
            cellPoint: cell.p2,
            cell: cell,
            channelComponent: channel.component,
        )
        let d3 = emitDistanceToDotRadius(
            channelSample: s3,
            cellPoint: cell.p3,
            cell: cell,
            channelComponent: channel.component,
        )
        let d4 = emitDistanceToDotRadius(
            channelSample: s4,
            cellPoint: cell.p4,
            cell: cell,
            channelComponent: channel.component,
        )
        let res = next("dotRes")
        emit("float \(res) = 0.0;")
        for distance in [d1, d2, d3, d4] {
            emit("if (\(distance) > 0.0) {")
            emit("    \(res) = \(res) + clamp(\(distance) / \(aa), 0.0, 1.0);", indent: "            ")
            emit("}")
        }
        emit("\(res) = clamp(\(res), 0.0, 1.0);")
        return res
    }

    private mutating func emitBlendColour(output: String, a: String, b: String, t: String) {
        emit("float \(output) = 0.0;")
        emit("if (blendingMode == 1) {")
        emit("    \(output) = \(a) * \(t) + \(b) * (1.0 - \(t));", indent: "            ")
        emit("} else if (blendingMode == 3) {")
        let add = next("blendAdd")
        emit("    float \(add) = min(1.0, \(a) + \(b));", indent: "            ")
        emit("    \(output) = \(a) * (1.0 - \(t)) + \(add) * \(t);", indent: "            ")
        emit("} else if (blendingMode == 2) {")
        let multiply = next("blendMultiply")
        emit("    float \(multiply) = max(0.0, \(a) * \(b));", indent: "            ")
        emit("    \(output) = \(a) * (1.0 - \(t)) + \(multiply) * \(t);", indent: "            ")
        emit("} else if (blendingMode == 4) {")
        let lighter = next("blendLighter")
        emit("    float \(lighter) = max(\(a), \(b));", indent: "            ")
        emit("    \(output) = \(a) * (1.0 - \(t)) + \(lighter) * \(t);", indent: "            ")
        emit("} else if (blendingMode == 5) {")
        let darker = next("blendDarker")
        emit("    float \(darker) = min(\(a), \(b));", indent: "            ")
        emit("    \(output) = \(a) * (1.0 - \(t)) + \(darker) * \(t);", indent: "            ")
        emit("} else {")
        emit("    \(output) = \(a) * \(t) + \(b) * (1.0 - \(t));", indent: "            ")
        emit("}")
    }
}

/// The RGB halftone shader definition for `HalftonePass`.
///
/// Shape codes are `1` dot, `2` ellipse, `3` line, `4` square, and `5` diamond. Blending
/// modes are `1` linear, `2` multiply, `3` add, `4` lighter, and `5` darker.
///
/// ```js
/// const halftonePass = new HalftonePass( { shape: 1, radius: 4 } );
/// composer.addPass( halftonePass );
/// ```
///
/// ```swift
/// let halftonePass = HalftonePass(params: HalftonePass.Parameters(shape: 1, radius: 4))
/// composer.addPass(halftonePass)
/// ```
@MainActor
public struct HalftoneShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// The default fragment shader that draws the RGB halftone pattern.
    public static let defaultFragmentShader = HalftoneShaderSource.defaultFragmentShader

    /// The default vertex shader that forwards `uv` to `vUV`.
    public static let defaultVertexShader = """
        varying vec2 vUV;
        void main() {
            vUV = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
        """

    /// Creates the halftone shader definition.
    ///
    /// - Parameters:
    ///   - name: The shader name. Defaults to `"HalftoneShader"`.
    ///   - uniforms: Uniform values for the shader.
    ///   - vertexShader: The vertex shader source.
    ///   - fragmentShader: The fragment shader source.
    public init(
        name: String = "HalftoneShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = HalftoneShader.defaultVertexShader,
        fragmentShader: String = HalftoneShader.defaultFragmentShader,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "shape": Uniform(Int(1)),
                "radius": Uniform(CGFloat(4)),
                "rotateR": Uniform(CGFloat.pi / 12.0),
                "rotateG": Uniform(CGFloat.pi / 12.0 * 2.0),
                "rotateB": Uniform(CGFloat.pi / 12.0 * 3.0),
                "scatter": Uniform(CGFloat(0)),
                "width": Uniform(CGFloat(1)),
                "height": Uniform(CGFloat(1)),
                "blending": Uniform(CGFloat(1)),
                "blendingMode": Uniform(Int(1)),
                "greyscale": Uniform(false),
                "disable": Uniform(false),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
        )
    }
}

/// A post-processing pass that applies an RGB halftone effect.
///
/// ```js
/// const params = {
///   shape: 1,
///   radius: 4,
///   rotateR: Math.PI / 12,
///   rotateG: Math.PI / 12 * 2,
///   rotateB: Math.PI / 12 * 3,
///   scatter: 0,
///   blending: 1,
///   blendingMode: 1,
///   greyscale: false,
///   disable: false
/// };
/// const halftonePass = new HalftonePass( params );
/// composer.addPass( halftonePass );
/// ```
///
/// ```swift
/// let halftonePass = HalftonePass(params: .init(shape: 1, radius: 4))
/// composer.addPass(halftonePass)
/// ```
@MainActor
public final class HalftonePass: ShaderPass {
    /// The constructor parameters accepted by ``HalftonePass``.
    @ThreeMemberwiseInit
    public struct Parameters: Sendable {
        /// The dot shape code: dot `1`, ellipse `2`, line `3`, square `4`, or diamond `5`.
        @ThreeInit(default: 1)
        public var shape: Int
        /// The dot radius in pixels.
        @ThreeInit(default: 4)
        public var radius: CGFloat
        /// The red channel pattern rotation in radians.
        @ThreeInit(default: CGFloat.pi / 12.0)
        public var rotateR: CGFloat
        /// The green channel pattern rotation in radians.
        @ThreeInit(default: CGFloat.pi / 12.0 * 2.0)
        public var rotateG: CGFloat
        /// The blue channel pattern rotation in radians.
        @ThreeInit(default: CGFloat.pi / 12.0 * 3.0)
        public var rotateB: CGFloat
        /// The per-cell scatter amount.
        @ThreeInit(default: 0)
        public var scatter: CGFloat
        /// The buffer width in pixels.
        @ThreeInit(default: 1)
        public var width: CGFloat
        /// The buffer height in pixels.
        @ThreeInit(default: 1)
        public var height: CGFloat
        /// The blend factor with the source colour.
        @ThreeInit(default: 1)
        public var blending: CGFloat
        /// The blending mode code: linear `1`, multiply `2`, add `3`, lighter `4`, or darker `5`.
        @ThreeInit(default: 1)
        public var blendingMode: Int
        /// Whether to convert the result to grayscale.
        @ThreeInit(default: false)
        public var greyscale: Bool
        /// Whether to bypass the halftone effect.
        @ThreeInit(default: false)
        public var disable: Bool
    }

    /// Creates a halftone pass.
    ///
    /// - Parameter params: The halftone parameters. Defaults to Three.js defaults.
    public init(params: Parameters = Parameters()) {
        super.init(shader: .halftone)
        let values = material.uniforms
        values["shape"]?.value = params.shape
        values["radius"]?.value = params.radius
        values["rotateR"]?.value = params.rotateR
        values["rotateG"]?.value = params.rotateG
        values["rotateB"]?.value = params.rotateB
        values["scatter"]?.value = params.scatter
        values["width"]?.value = params.width
        values["height"]?.value = params.height
        values["blending"]?.value = params.blending
        values["blendingMode"]?.value = params.blendingMode
        values["greyscale"]?.value = params.greyscale
        values["disable"]?.value = params.disable
    }

    /// Sets the width and height uniforms from the buffer size.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        material.uniforms["width"]?.value = CGFloat(max(1, width))
        material.uniforms["height"]?.value = CGFloat(max(1, height))
    }
}

extension ShaderPass.Shader {
    /// The halftone shader definition with fresh uniform values.
    public static var halftone: ShaderPass.Shader {
        HalftoneShader().shader
    }
}
