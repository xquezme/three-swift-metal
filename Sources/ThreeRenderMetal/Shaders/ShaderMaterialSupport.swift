import Foundation
import Metal
import ThreeMaterials
import ThreeShaderTranspiler

struct PreparedShaderSource: Equatable, Sendable {
    let source: String
    let removedLineCount: Int
}

enum GLSLSourcePrep {
    private static let uniformDeclarations: [(name: String, declaration: String)] = [
        ("modelMatrix", "uniform mat4 modelMatrix;"),
        ("modelViewMatrix", "uniform mat4 modelViewMatrix;"),
        ("projectionMatrix", "uniform mat4 projectionMatrix;"),
        ("viewMatrix", "uniform mat4 viewMatrix;"),
        ("normalMatrix", "uniform mat3 normalMatrix;"),
        ("cameraPosition", "uniform vec3 cameraPosition;"),
        ("isOrthographic", "uniform bool isOrthographic;"),
    ]

    private static let vertexAttributeDeclarations: [(name: String, declaration: String)] = [
        ("position", "attribute vec3 position;"),
        ("normal", "attribute vec3 normal;"),
        ("uv", "attribute vec2 uv;"),
    ]

    private static let declarationPattern =
        #"\b(?:uniform|attribute|varying)\s+(?:bool|float|int|vec2|vec3|vec4|mat3|mat4|sampler2D)\s+([A-Za-z_][A-Za-z0-9_]*)"#

    private static let glslChunks: [String: String] = [
        "tonemapping_fragment": """
        #if defined( TONE_MAPPING )
            gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
        #endif
        """,
        "colorspace_fragment": """
        gl_FragColor = linearToOutputTexel( gl_FragColor );
        """,
        "common": #"""
        #define PI 3.141592653589793
        #define PI2 6.283185307179586
        #define PI_HALF 1.5707963267948966
        #define RECIPROCAL_PI 0.3183098861837907
        #define RECIPROCAL_PI2 0.15915494309189535
        #define EPSILON 1e-6

        #ifndef saturate
        #define saturate( a ) clamp( a, 0.0, 1.0 )
        #endif
        #define whiteComplement( a ) ( 1.0 - saturate( a ) )

        float pow2( const in float x ) { return x*x; }
        vec3 pow2( const in vec3 x ) { return x*x; }
        float pow3( const in float x ) { return x*x*x; }
        float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
        float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
        float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }

        float rand( const in vec2 uv ) {
            const float a = 12.9898;
            const float b = 78.233;
            const float c = 43758.5453;
            float dt = dot( uv.xy, vec2( a,b ) );
            float sn = mod( dt, PI );
            return fract( sin( sn ) * c );
        }

        #ifdef HIGH_PRECISION
            float precisionSafeLength( vec3 v ) { return length( v ); }
        #else
            float precisionSafeLength( vec3 v ) {
                float maxComponent = max3( abs( v ) );
                return length( v / maxComponent ) * maxComponent;
            }
        #endif

        struct IncidentLight {
            vec3 color;
            vec3 direction;
            bool visible;
        };

        struct ReflectedLight {
            vec3 directDiffuse;
            vec3 directSpecular;
            vec3 indirectDiffuse;
            vec3 indirectSpecular;
        };

        vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
            return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
        }

        #define inverseTransformDirection transformDirectionByInverseViewMatrix

        vec3 transformNormalByInverseViewMatrix( in vec3 normal, in mat4 viewMatrix ) {
            return normalize( ( vec4( normal, 0.0 ) * viewMatrix ).xyz );
        }

        vec3 transformDirectionByInverseViewMatrix( in vec3 dir, in mat4 viewMatrix ) {
            return normalize( ( vec4( dir, 0.0 ) * viewMatrix ).xyz );
        }

        bool isPerspectiveMatrix( mat4 m ) {
            return m[ 2 ][ 3 ] == - 1.0;
        }

        vec2 equirectUv( in vec3 dir ) {
            float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
            float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
            return vec2( u, v );
        }

        vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
            return RECIPROCAL_PI * diffuseColor;
        }

        vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
            float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
            return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
        }

        float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
            float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
            return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
        }
        """#,
        "packing": #"""
        vec3 packNormalToRGB( const in vec3 normal ) {
            return normalize( normal ) * 0.5 + 0.5;
        }

        vec3 unpackRGBToNormal( const in vec3 rgb ) {
            return 2.0 * rgb.xyz - 1.0;
        }

        const float PackUpscale = 256. / 255.;
        const float UnpackDownscale = 255. / 256.;
        const float ShiftRight8 = 1. / 256.;
        const float Inv255 = 1. / 255.;

        const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );

        const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
        const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
        const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );

        vec4 packDepthToRGBA( const in float v ) {
            if ( v <= 0.0 ) return vec4( 0., 0., 0., 0. );
            if ( v >= 1.0 ) return vec4( 1., 1., 1., 1. );
            float scaled = v * PackFactors.a;
            float af = fract( scaled );
            float vuf = floor( scaled );
            float bf = fract( vuf * ShiftRight8 );
            vuf = floor( vuf * ShiftRight8 );
            float gf = fract( vuf * ShiftRight8 );
            vuf = floor( vuf * ShiftRight8 );
            return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
        }

        vec3 packDepthToRGB( const in float v ) {
            if ( v <= 0.0 ) return vec3( 0., 0., 0. );
            if ( v >= 1.0 ) return vec3( 1., 1., 1. );
            float scaled = v * PackFactors.b;
            float bf = fract( scaled );
            float vuf = floor( scaled );
            float gf = fract( vuf * ShiftRight8 );
            vuf = floor( vuf * ShiftRight8 );
            return vec3( vuf * Inv255, gf * PackUpscale, bf );
        }

        vec2 packDepthToRG( const in float v ) {
            if ( v <= 0.0 ) return vec2( 0., 0. );
            if ( v >= 1.0 ) return vec2( 1., 1. );
            float scaled = v * 256.;
            float gf = fract( scaled );
            float vuf = floor( scaled );
            return vec2( vuf * Inv255, gf );
        }

        float unpackRGBAToDepth( const in vec4 v ) {
            return dot( v, UnpackFactors4 );
        }

        float unpackRGBToDepth( const in vec3 v ) {
            return dot( v, UnpackFactors3 );
        }

        float unpackRGToDepth( const in vec2 v ) {
            return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
        }

        vec4 pack2HalfToRGBA( const in vec2 v ) {
            vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
            return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
        }

        vec2 unpackRGBATo2Half( const in vec4 v ) {
            return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
        }

        float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
            return ( viewZ + near ) / ( near - far );
        }

        float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
        #ifdef USE_REVERSED_DEPTH_BUFFER
            return depth * ( far - near ) - far;
        #else
            return depth * ( near - far ) - near;
        #endif
        }

        float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
            return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
        }

        float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
        #ifdef USE_REVERSED_DEPTH_BUFFER
            return ( near * far ) / ( ( near - far ) * depth - near );
        #else
            return ( near * far ) / ( ( far - near ) * depth - far );
        #endif
        }
        """#,
    ]

    private static let colorSpacePars = """
        vec4 linearTransferOETF( vec4 value ) {
            return value;
        }

        vec4 sRGBTransferOETF( vec4 value ) {
            vec3 color = value.rgb;
            color.r = color.r <= 0.0031308 ? color.r * 12.92 : 1.055 * pow( color.r, 1.0 / 2.4 ) - 0.055;
            color.g = color.g <= 0.0031308 ? color.g * 12.92 : 1.055 * pow( color.g, 1.0 / 2.4 ) - 0.055;
            color.b = color.b <= 0.0031308 ? color.b * 12.92 : 1.055 * pow( color.b, 1.0 / 2.4 ) - 0.055;
            return vec4( color, value.a );
        }

        vec4 linearToOutputTexel( vec4 value ) {
        #ifdef SRGB_TRANSFER
            return sRGBTransferOETF( value );
        #else
            return linearTransferOETF( value );
        #endif
        }
        """

    private static let toneMappingPars = #"""
        #ifndef saturate
        #define saturate( a ) clamp( a, 0.0, 1.0 )
        #endif

        uniform float toneMappingExposure;

        vec3 LinearToneMapping( vec3 color ) {
            return saturate( toneMappingExposure * color );
        }

        vec3 ReinhardToneMapping( vec3 color ) {
            color *= toneMappingExposure;
            return saturate( color / ( vec3( 1.0 ) + color ) );
        }

        vec3 CineonToneMapping( vec3 color ) {
            color *= toneMappingExposure;
            color = max( vec3( 0.0 ), color - 0.004 );
            return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
        }

        vec3 RRTAndODTFit( vec3 v ) {
            vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
            vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
            return a / b;
        }

        vec3 ACESFilmicToneMapping( vec3 color ) {
            const mat3 ACESInputMat = mat3(
                vec3( 0.59719, 0.07600, 0.02840 ),
                vec3( 0.35458, 0.90834, 0.13383 ),
                vec3( 0.04823, 0.01566, 0.83777 )
            );
            const mat3 ACESOutputMat = mat3(
                vec3( 1.60475, -0.10208, -0.00327 ),
                vec3( -0.53108, 1.10813, -0.07276 ),
                vec3( -0.07367, -0.00605, 1.07602 )
            );
            color *= toneMappingExposure / 0.6;
            color = ACESInputMat * color;
            color = RRTAndODTFit( color );
            color = ACESOutputMat * color;
            return saturate( color );
        }

        const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
            vec3( 1.6605, -0.1246, -0.0182 ),
            vec3( -0.5876, 1.1329, -0.1006 ),
            vec3( -0.0728, -0.0083, 1.1187 )
        );

        const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
            vec3( 0.6274, 0.0691, 0.0164 ),
            vec3( 0.3293, 0.9195, 0.0880 ),
            vec3( 0.0433, 0.0113, 0.8956 )
        );

        vec3 agxDefaultContrastApprox( vec3 x ) {
            vec3 x2 = x * x;
            vec3 x4 = x2 * x2;
            return 15.5 * x4 * x2
                - 40.14 * x4 * x
                + 31.96 * x4
                - 6.868 * x2 * x
                + 0.4298 * x2
                + 0.1191 * x
                - 0.00232;
        }

        vec3 AgXToneMapping( vec3 color ) {
            const mat3 AgXInsetMatrix = mat3(
                vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
                vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
                vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
            );
            const mat3 AgXOutsetMatrix = mat3(
                vec3( 1.1271005818144368, -0.1413297634984383, -0.14132976349843826 ),
                vec3( -0.11060664309660323, 1.157823702216272, -0.11060664309660294 ),
                vec3( -0.016493938717834573, -0.016493938717834257, 1.2519364065950405 )
            );
            const float AgxMinEv = -12.47393;
            const float AgxMaxEv = 4.026069;
            color *= toneMappingExposure;
            color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
            color = AgXInsetMatrix * color;
            color = max( color, vec3( 1e-10 ) );
            color = log2( color );
            color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
            color = clamp( color, 0.0, 1.0 );
            color = agxDefaultContrastApprox( color );
            color = AgXOutsetMatrix * color;
            color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
            color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
            return clamp( color, 0.0, 1.0 );
        }

        vec3 NeutralToneMapping( vec3 color ) {
            const float StartCompression = 0.8 - 0.04;
            const float Desaturation = 0.15;
            color *= toneMappingExposure;
            float x = min( color.r, min( color.g, color.b ) );
            float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
            color -= offset;
            float peak = max( color.r, max( color.g, color.b ) );
            if ( peak < StartCompression ) return color;
            float d = 1.0 - StartCompression;
            float newPeak = 1.0 - d * d / ( peak + d - StartCompression );
            color *= newPeak / peak;
            float g = 1.0 - 1.0 / ( Desaturation * ( peak - newPeak ) + 1.0 );
            return mix( color, vec3( newPeak ), g );
        }

        vec3 CustomToneMapping( vec3 color ) {
            return color;
        }

        #if defined( TONE_MAPPING_ACES )
            #define TONE_MAPPING_FUNCTION( color ) ACESFilmicToneMapping( color )
        #elif defined( TONE_MAPPING_AGX )
            #define TONE_MAPPING_FUNCTION( color ) AgXToneMapping( color )
        #elif defined( TONE_MAPPING_NEUTRAL )
            #define TONE_MAPPING_FUNCTION( color ) NeutralToneMapping( color )
        #elif defined( TONE_MAPPING_CINEON )
            #define TONE_MAPPING_FUNCTION( color ) CineonToneMapping( color )
        #elif defined( TONE_MAPPING_REINHARD )
            #define TONE_MAPPING_FUNCTION( color ) ReinhardToneMapping( color )
        #elif defined( TONE_MAPPING_CUSTOM )
            #define TONE_MAPPING_FUNCTION( color ) CustomToneMapping( color )
        #else
            #define TONE_MAPPING_FUNCTION( color ) LinearToneMapping( color )
        #endif

        vec3 toneMapping( vec3 color ) {
            return TONE_MAPPING_FUNCTION( color );
        }
        """#

    static func resolveIncludes(in source: String) -> String {
        var output: [String] = []
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            let text = String(line)
            let trimmed = text.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("#include") else {
                output.append(text)
                continue
            }
            let remainder = trimmed.dropFirst("#include".count).trimmingCharacters(in: .whitespaces)
            guard remainder.hasPrefix("<"), remainder.hasSuffix(">") else {
                output.append(text)
                continue
            }
            let name = String(remainder.dropFirst().dropLast())
            if let chunk = glslChunks[name] {
                output.append(chunk)
            } else {
                output.append(text)
            }
        }
        return output.joined(separator: "\n")
    }

    static func prepare(
        source: String,
        stage: ShaderStage,
        isRaw: Bool,
        defines: [String: String] = [:],
    ) -> PreparedShaderSource {
        let resolved = resolveIncludes(in: source)
        guard !isRaw else {
            return PreparedShaderSource(source: resolved, removedLineCount: 0)
        }
        let declared = declaredIdentifiers(in: resolved)
        var prefixParts: [String] = []
        var declarations: [String] = []
        for entry in uniformDeclarations where !declared.contains(entry.name) {
            declarations.append(entry.declaration)
        }
        if stage == .vertex {
            for entry in vertexAttributeDeclarations where !declared.contains(entry.name) {
                declarations.append(entry.declaration)
            }
        }
        if !declarations.isEmpty {
            prefixParts.append(declarations.joined(separator: "\n"))
        }
        if stage == .fragment {
            prefixParts.append(colorSpacePars)
            if defines["TONE_MAPPING"] != nil {
                prefixParts.append(toneMappingPars)
            }
        }
        guard !prefixParts.isEmpty else {
            return PreparedShaderSource(source: resolved, removedLineCount: 0)
        }
        let prefix = prefixParts.joined(separator: "\n") + "\n"
        let removedLineCount = prefix.reduce(into: 0) { count, character in
            if character == "\n" { count += 1 }
        }
        return PreparedShaderSource(source: prefix + resolved, removedLineCount: removedLineCount)
    }

    private static func declaredIdentifiers(in source: String) -> Set<String> {
        let cleaned = strippingComments(source)
        guard let regex = try? NSRegularExpression(pattern: declarationPattern) else { return [] }
        let nsSource = cleaned as NSString
        var names: Set<String> = []
        for match in regex.matches(in: cleaned, range: NSRange(location: 0, length: nsSource.length))
        where match.numberOfRanges > 1 {
            names.insert(nsSource.substring(with: match.range(at: 1)))
        }
        return names
    }

    private static func strippingComments(_ source: String) -> String {
        let scalars = Array(source.unicodeScalars)
        var result = String.UnicodeScalarView()
        var index = 0
        var inLineComment = false
        var inBlockComment = false
        while index < scalars.count {
            let scalar = scalars[index]
            if inLineComment {
                if scalar == "\n" {
                    inLineComment = false
                    result.append(scalar)
                }
                index += 1
                continue
            }
            if inBlockComment {
                if scalar == "*", index + 1 < scalars.count, scalars[index + 1] == "/" {
                    inBlockComment = false
                    result.append(" ")
                    index += 2
                } else {
                    if scalar == "\n" {
                        result.append(scalar)
                    }
                    index += 1
                }
                continue
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "/" {
                inLineComment = true
                index += 2
                continue
            }
            if scalar == "/", index + 1 < scalars.count, scalars[index + 1] == "*" {
                inBlockComment = true
                index += 2
                continue
            }
            result.append(scalar)
            index += 1
        }
        return String(result)
    }
}

enum ShaderMaterialDiagnostics {
    @MainActor
    static func label(for material: ShaderMaterial) -> String {
        let name = material.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? material.type : "\(name) (\(material.type))"
    }

    static func transpilerError(
        _ error: ShaderTranspilerError,
        stage: ShaderStage,
        removedLineCount: Int,
        label: String,
    ) -> MetalRenderError {
        let line = error.line > removedLineCount ? error.line - removedLineCount : error.line
        var lines = [
            "material: \(label)",
            "stage: \(stageName(stage))",
            "line: \(line), column: \(error.column)",
        ]
        lines.append("message: \(error.message)")
        return .shaderCompilation(lines.joined(separator: "\n"))
    }

    static func error(label: String, stage: ShaderStage? = nil, message: String) -> MetalRenderError {
        var lines = ["material: \(label)"]
        if let stage {
            lines.append("stage: \(stageName(stage))")
        }
        lines.append("message: \(message)")
        return .shaderCompilation(lines.joined(separator: "\n"))
    }

    private static func stageName(_ stage: ShaderStage) -> String {
        stage == .vertex ? "vertex" : "fragment"
    }
}

enum ShaderVertexDescriptorBuilder {
    private struct Mapping {
        let offset: Int
        let format: MTLVertexFormat
        let type: ShaderValueType
    }

    private static let mappings: [String: Mapping] = [
        "position": Mapping(offset: 0, format: .float3, type: .vec3),
        "uv": Mapping(offset: 12, format: .float2, type: .vec2),
        "normal": Mapping(offset: 20, format: .float3, type: .vec3),
    ]

    @MainActor
    static func make(attributes: [ShaderAttribute], label: String) throws -> MTLVertexDescriptor {
        let descriptor = MTLVertexDescriptor()
        for (index, attribute) in attributes.enumerated() {
            guard let mapping = mappings[attribute.name] else {
                throw ShaderMaterialDiagnostics.error(
                    label: label,
                    message:
                        "vertex attribute '\(attribute.name)' is not supported; ShaderMaterial supports position, normal, and uv",
                )
            }
            guard attribute.type == mapping.type else {
                throw ShaderMaterialDiagnostics.error(
                    label: label,
                    message:
                        "vertex attribute '\(attribute.name)' must be declared as \(mapping.type.rawValue), found \(attribute.type.rawValue)",
                )
            }
            descriptor.attributes[index].format = mapping.format
            descriptor.attributes[index].offset = mapping.offset
            descriptor.attributes[index].bufferIndex = 1
        }
        descriptor.layouts[1].stride = GeometryUploader.vertexStride
        descriptor.layouts[1].stepFunction = .perVertex
        descriptor.layouts[1].stepRate = 1
        return descriptor
    }
}

enum ShaderMaterialMSL {
    static func combinedSource(vertex: TranspiledShader, fragment: TranspiledShader) -> String {
        let vertexScoped = stageScoped(vertex.msl, prefix: "ThreeVertex")
        let fragmentScoped = stageScoped(fragment.msl, prefix: "ThreeFragment")
        let collisions = topLevelSymbols(in: vertexScoped)
            .intersection(topLevelSymbols(in: fragmentScoped))
        guard !collisions.isEmpty else {
            return vertexScoped + "\n" + fragmentScoped
        }
        return renameSymbols(vertexScoped, symbols: collisions, prefix: "threeVertex_")
            + "\n"
            + renameSymbols(fragmentScoped, symbols: collisions, prefix: "threeFragment_")
    }

    private static func stageScoped(_ msl: String, prefix: String) -> String {
        msl
            .replacingOccurrences(of: "ThreeUniforms", with: "\(prefix)Uniforms")
            .replacingOccurrences(of: "ThreeVaryings", with: "\(prefix)Varyings")
    }

    private static func topLevelSymbols(in msl: String) -> Set<String> {
        let patterns = [
            #"^struct\s+([A-Za-z_][A-Za-z0-9_]*)"#,
            #"^constant\s+[A-Za-z_][A-Za-z0-9_]*\s+([A-Za-z_][A-Za-z0-9_]*)\s*="#,
            #"^(?:inline\s+)?[A-Za-z_][A-Za-z0-9_]*\s+([A-Za-z_][A-Za-z0-9_]*)\s*\("#,
        ]
        var symbols: Set<String> = []
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else {
                continue
            }
            let nsSource = msl as NSString
            for match in regex.matches(in: msl, range: NSRange(location: 0, length: nsSource.length)) {
                guard match.numberOfRanges > 1 else { continue }
                let name = nsSource.substring(with: match.range(at: 1))
                if name != "vertex_main" && name != "fragment_main" {
                    symbols.insert(name)
                }
            }
        }
        return symbols
    }

    private static func renameSymbols(_ msl: String, symbols: Set<String>, prefix: String) -> String {
        var result = msl
        for symbol in symbols.sorted() {
            let pattern = #"(?<![.\w])"# + NSRegularExpression.escapedPattern(for: symbol) + #"\b"#
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let nsSource = result as NSString
            result = regex.stringByReplacingMatches(
                in: result,
                range: NSRange(location: 0, length: nsSource.length),
                withTemplate: prefix + symbol,
            )
        }
        return result
    }
}
