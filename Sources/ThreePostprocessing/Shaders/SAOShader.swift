import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// A scalable ambient obscurance shader used by scalable ambient obscurance passes.
///
/// ```js
/// const material = new ShaderMaterial( SAOShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: SAOShader().shader)
/// ```
@MainActor
public struct SAOShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDepth`, `tDiffuse`, `tNormal`, `size`, `cameraNear`,
    /// `cameraFar`, `cameraProjectionMatrix`, `cameraInverseProjectionMatrix`, `scale`,
    /// `intensity`, `bias`, `minResolution`, `kernelRadius`, and `randomSeed`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The default vertex shader source.
    public static let defaultVertexShader = """
        varying vec2 vUv;
        void main() {
            vUv = uv;
            gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        }
        """

    /// The default fragment shader source.
    public static let defaultFragmentShader = #"""
        #include <common>
        varying vec2 vUv;
        #if DIFFUSE_TEXTURE == 1
        uniform sampler2D tDiffuse;
        #endif
        uniform highp sampler2D tDepth;
        uniform highp sampler2D tNormal;
        uniform float cameraNear;
        uniform float cameraFar;
        uniform mat4 cameraProjectionMatrix;
        uniform mat4 cameraInverseProjectionMatrix;
        uniform float scale;
        uniform float intensity;
        uniform float bias;
        uniform float kernelRadius;
        uniform float minResolution;
        uniform vec2 size;
        uniform float randomSeed;
        #include <packing>
        vec4 getDefaultColor( const in vec2 screenPosition ) {
            #if DIFFUSE_TEXTURE == 1
            return texture2D( tDiffuse, vUv );
            #else
            return vec4( 1.0 );
            #endif
        }
        float getDepth( const in vec2 screenPosition ) {
            return texture2D( tDepth, screenPosition ).x;
        }
        float getViewZ( const in float depth ) {
            #if PERSPECTIVE_CAMERA == 1
            return perspectiveDepthToViewZ( depth, cameraNear, cameraFar );
            #else
            return orthographicDepthToViewZ( depth, cameraNear, cameraFar );
            #endif
        }
        vec3 getViewPosition( const in vec2 screenPosition, const in float depth, const in float viewZ ) {
            float clipW = cameraProjectionMatrix[2][3] * viewZ + cameraProjectionMatrix[3][3];
            vec4 clipPosition = vec4( ( vec3( screenPosition, depth ) - 0.5 ) * 2.0, 1.0 );
            clipPosition *= clipW;
            return ( cameraInverseProjectionMatrix * clipPosition ).xyz;
        }
        vec3 getViewNormal( const in vec3 viewPosition, const in vec2 screenPosition ) {
            return unpackRGBToNormal( texture2D( tNormal, screenPosition ).xyz );
        }
        float scaleDividedByCameraFar;
        float minResolutionMultipliedByCameraFar;
        float getOcclusion( const in vec3 centerViewPosition, const in vec3 centerViewNormal, const in vec3 sampleViewPosition ) {
            vec3 viewDelta = sampleViewPosition - centerViewPosition;
            float viewDistance = length( viewDelta );
            float scaledScreenDistance = scaleDividedByCameraFar * viewDistance;
            return max(0.0, (dot(centerViewNormal, viewDelta) - minResolutionMultipliedByCameraFar) / scaledScreenDistance - bias) / (1.0 + pow2( scaledScreenDistance ) );
        }
        const float ANGLE_STEP = PI2 * float( NUM_RINGS ) / float( NUM_SAMPLES );
        const float INV_NUM_SAMPLES = 1.0 / float( NUM_SAMPLES );
        float getAmbientOcclusion( const in vec3 centerViewPosition ) {
            scaleDividedByCameraFar = scale / cameraFar;
            minResolutionMultipliedByCameraFar = minResolution * cameraFar;
            vec3 centerViewNormal = getViewNormal( centerViewPosition, vUv );
            float angle = rand( vUv + randomSeed ) * PI2;
            vec2 radius = vec2( kernelRadius * INV_NUM_SAMPLES ) / size;
            vec2 radiusStep = radius;
            float occlusionSum = 0.0;
            float weightSum = 0.0;
            for( int i = 0; i < NUM_SAMPLES; i ++ ) {
                vec2 sampleUv = vUv + vec2( cos( angle ), sin( angle ) ) * radius;
                radius += radiusStep;
                angle += ANGLE_STEP;
                float sampleDepth = getDepth( sampleUv );
                #ifdef USE_REVERSED_DEPTH_BUFFER
                if( sampleDepth <= 0.0 + EPSILON ) {
                    continue;
                }
                #else
                if( sampleDepth >= 1.0 - EPSILON ) {
                    continue;
                }
                #endif
                float sampleViewZ = getViewZ( sampleDepth );
                vec3 sampleViewPosition = getViewPosition( sampleUv, sampleDepth, sampleViewZ );
                occlusionSum += getOcclusion( centerViewPosition, centerViewNormal, sampleViewPosition );
                weightSum += 1.0;
            }
            if( weightSum == 0.0 ) discard;
            return occlusionSum * ( intensity / weightSum );
        }
        void main() {
            float centerDepth = getDepth( vUv );
            #ifdef USE_REVERSED_DEPTH_BUFFER
            if( centerDepth <= 0.0 + EPSILON ) {
                discard;
            }
            #else
            if( centerDepth >= 1.0 - EPSILON ) {
                discard;
            }
            #endif
            float centerViewZ = getViewZ( centerDepth );
            vec3 viewPosition = getViewPosition( vUv, centerDepth, centerViewZ );
            float ambientOcclusion = getAmbientOcclusion( viewPosition );
            gl_FragColor = getDefaultColor( vUv );
            gl_FragColor.xyz *= 1.0 - ambientOcclusion;
        }
        """#

    /// The default preprocessor definitions.
    public static let defaultDefines = [
        "NUM_SAMPLES": "7",
        "NUM_RINGS": "4",
        "DIFFUSE_TEXTURE": "0",
        "PERSPECTIVE_CAMERA": "1",
    ]

    /// Creates the shader definition.
    public init(
        name: String = "SAOShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = SAOShader.defaultVertexShader,
        fragmentShader: String = SAOShader.defaultFragmentShader,
        defines: [String: String] = SAOShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDepth": Uniform(Texture()),
                "tDiffuse": Uniform(Texture()),
                "tNormal": Uniform(Texture()),
                "size": Uniform(Vector2(512, 512)),
                "cameraNear": Uniform(CGFloat(1)),
                "cameraFar": Uniform(CGFloat(100)),
                "cameraProjectionMatrix": Uniform(Matrix4()),
                "cameraInverseProjectionMatrix": Uniform(Matrix4()),
                "scale": Uniform(CGFloat(1)),
                "intensity": Uniform(CGFloat(0.1)),
                "bias": Uniform(CGFloat(0.5)),
                "minResolution": Uniform(CGFloat(0)),
                "kernelRadius": Uniform(CGFloat(100)),
                "randomSeed": Uniform(CGFloat(0)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }

    /// The shader definition wrapped for ``ShaderPass``.
    public var shader: ShaderPass.Shader {
        ShaderPass.Shader(
            name: name,
            uniforms: uniforms,
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            defines: defines,
        )
    }
}

extension ShaderPass.Shader {
    /// The scalable ambient obscurance shader definition.
    public static var sao: ShaderPass.Shader {
        SAOShader().shader
    }
}
