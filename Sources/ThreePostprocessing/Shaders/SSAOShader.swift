import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// A screen-space ambient occlusion shader.
///
/// ```js
/// const material = new ShaderMaterial( SSAOShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: SSAOShader().shader)
/// ```
@MainActor
public struct SSAOShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tNormal`, `tDepth`, `tNoise`, `kernel`, `cameraNear`,
    /// `cameraFar`, `resolution`, `cameraProjectionMatrix`, `cameraInverseProjectionMatrix`,
    /// `kernelRadius`, `minDistance`, and `maxDistance`.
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
        uniform highp sampler2D tNormal;
        uniform highp sampler2D tDepth;
        uniform sampler2D tNoise;
        uniform vec3 kernel[ KERNEL_SIZE ];
        uniform vec2 resolution;
        uniform float cameraNear;
        uniform float cameraFar;
        uniform mat4 cameraProjectionMatrix;
        uniform mat4 cameraInverseProjectionMatrix;
        uniform float kernelRadius;
        uniform float minDistance;
        uniform float maxDistance;
        varying vec2 vUv;
        #include <packing>
        #ifdef USE_REVERSED_DEPTH_BUFFER
            const float depthThreshold = 0.0;
        #else
            const float depthThreshold = 1.0;
        #endif
        float getDepth( const in vec2 screenPosition ) {
            return texture2D( tDepth, screenPosition ).x;
        }
        float getLinearDepth( const in vec2 screenPosition ) {
            #if PERSPECTIVE_CAMERA == 1
                float fragCoordZ = texture2D( tDepth, screenPosition ).x;
                float viewZ = perspectiveDepthToViewZ( fragCoordZ, cameraNear, cameraFar );
                return viewZToOrthographicDepth( viewZ, cameraNear, cameraFar );
            #else
                return texture2D( tDepth, screenPosition ).x;
            #endif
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
        vec3 getViewNormal( const in vec2 screenPosition ) {
            return unpackRGBToNormal( texture2D( tNormal, screenPosition ).xyz );
        }
        void main() {
            float depth = getDepth( vUv );
            if ( depth == depthThreshold ) {
                gl_FragColor = vec4( 1.0 );
            } else {
                float viewZ = getViewZ( depth );
                vec3 viewPosition = getViewPosition( vUv, depth, viewZ );
                vec3 viewNormal = getViewNormal( vUv );
                vec2 noiseScale = vec2( resolution.x / 4.0, resolution.y / 4.0 );
                vec3 random = vec3( texture2D( tNoise, vUv * noiseScale ).r );
                vec3 tangent = normalize( random - viewNormal * dot( random, viewNormal ) );
                vec3 bitangent = cross( viewNormal, tangent );
                mat3 kernelMatrix = mat3( tangent, bitangent, viewNormal );
                float occlusion = 0.0;
                for ( int i = 0; i < KERNEL_SIZE; i ++ ) {
                    vec3 sampleVector = kernelMatrix * kernel[ i ];
                    vec3 samplePoint = viewPosition + ( sampleVector * kernelRadius );
                    vec4 samplePointNDC = cameraProjectionMatrix * vec4( samplePoint, 1.0 );
                    samplePointNDC /= samplePointNDC.w;
                    vec2 samplePointUv = samplePointNDC.xy * 0.5 + 0.5;
                    float realDepth = getLinearDepth( samplePointUv );
                    float sampleDepth = viewZToOrthographicDepth( samplePoint.z, cameraNear, cameraFar );
                    float delta = sampleDepth - realDepth;
                    if ( delta > minDistance && delta < maxDistance ) {
                        occlusion += 1.0;
                    }
                }
                occlusion = clamp( occlusion / float( KERNEL_SIZE ), 0.0, 1.0 );
                gl_FragColor = vec4( vec3( 1.0 - occlusion ), 1.0 );
            }
        }
        """#

    /// The default preprocessor definitions.
    public static let defaultDefines = [
        "PERSPECTIVE_CAMERA": "1",
        "KERNEL_SIZE": "32",
    ]

    /// Creates the shader definition.
    public init(
        name: String = "SSAOShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = SSAOShader.defaultVertexShader,
        fragmentShader: String = SSAOShader.defaultFragmentShader,
        defines: [String: String] = SSAOShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tNormal": Uniform(Texture()),
                "tDepth": Uniform(Texture()),
                "tNoise": Uniform(Texture()),
                "kernel": Uniform([Vector3]()),
                "cameraNear": Uniform(CGFloat(0)),
                "cameraFar": Uniform(CGFloat(0)),
                "resolution": Uniform(Vector2()),
                "cameraProjectionMatrix": Uniform(Matrix4()),
                "cameraInverseProjectionMatrix": Uniform(Matrix4()),
                "kernelRadius": Uniform(CGFloat(8)),
                "minDistance": Uniform(CGFloat(0.005)),
                "maxDistance": Uniform(CGFloat(0.05)),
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

/// A depth visualization shader used by screen-space ambient occlusion passes.
///
/// ```js
/// const material = new ShaderMaterial( SSAODepthShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: SSAODepthShader().shader)
/// ```
@MainActor
public struct SSAODepthShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDepth`, `cameraNear`, and `cameraFar`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The default vertex shader source.
    public static let defaultVertexShader = SSAOShader.defaultVertexShader

    /// The default fragment shader source.
    public static let defaultFragmentShader = #"""
        uniform sampler2D tDepth;
        uniform float cameraNear;
        uniform float cameraFar;
        varying vec2 vUv;
        #include <packing>
        float getLinearDepth( const in vec2 screenPosition ) {
            #if PERSPECTIVE_CAMERA == 1
                float fragCoordZ = texture2D( tDepth, screenPosition ).x;
                float viewZ = perspectiveDepthToViewZ( fragCoordZ, cameraNear, cameraFar );
                return viewZToOrthographicDepth( viewZ, cameraNear, cameraFar );
            #else
                return texture2D( tDepth, screenPosition ).x;
            #endif
        }
        void main() {
            float depth = getLinearDepth( vUv );
            gl_FragColor = vec4( vec3( 1.0 - depth ), 1.0 );
        }
        """#

    /// The default preprocessor definitions.
    public static let defaultDefines = ["PERSPECTIVE_CAMERA": "1"]

    /// Creates the shader definition.
    public init(
        name: String = "SSAODepthShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = SSAODepthShader.defaultVertexShader,
        fragmentShader: String = SSAODepthShader.defaultFragmentShader,
        defines: [String: String] = SSAODepthShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDepth": Uniform(Texture()),
                "cameraNear": Uniform(CGFloat(0)),
                "cameraFar": Uniform(CGFloat(0)),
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

/// A box blur shader for screen-space ambient occlusion results.
///
/// ```js
/// const material = new ShaderMaterial( SSAOBlurShader );
/// ```
///
/// ```swift
/// let pass = ShaderPass(shader: SSAOBlurShader().shader)
/// ```
@MainActor
public struct SSAOBlurShader: Sendable {
    /// The shader name.
    public var name: String

    /// The shader uniforms: `tDiffuse` and `resolution`.
    public var uniforms: [String: Uniform]

    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Preprocessor definitions passed to the shader material.
    public var defines: [String: String]

    /// The default vertex shader source.
    public static let defaultVertexShader = SSAOShader.defaultVertexShader

    /// The default fragment shader source.
    public static let defaultFragmentShader = #"""
        uniform sampler2D tDiffuse;
        uniform vec2 resolution;
        varying vec2 vUv;
        void main() {
            vec2 texelSize = ( 1.0 / resolution );
            float result = 0.0;
            for ( int i = - 2; i <= 2; i ++ ) {
                for ( int j = - 2; j <= 2; j ++ ) {
                    vec2 offset = ( vec2( float( i ), float( j ) ) ) * texelSize;
                    result += texture2D( tDiffuse, vUv + offset ).r;
                }
            }
            gl_FragColor = vec4( vec3( result / ( 5.0 * 5.0 ) ), 1.0 );
        }
        """#

    /// The default preprocessor definitions.
    public static let defaultDefines: [String: String] = [:]

    /// Creates the shader definition.
    public init(
        name: String = "SSAOBlurShader",
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = SSAOBlurShader.defaultVertexShader,
        fragmentShader: String = SSAOBlurShader.defaultFragmentShader,
        defines: [String: String] = SSAOBlurShader.defaultDefines,
    ) {
        self.name = name
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "resolution": Uniform(Vector2()),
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
    /// The screen-space ambient occlusion shader definition.
    public static var ssao: ShaderPass.Shader {
        SSAOShader().shader
    }

    /// The screen-space ambient occlusion depth shader definition.
    public static var ssaoDepth: ShaderPass.Shader {
        SSAODepthShader().shader
    }

    /// The screen-space ambient occlusion blur shader definition.
    public static var ssaoBlur: ShaderPass.Shader {
        SSAOBlurShader().shader
    }
}
