import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Ground-truth ambient occlusion shaders.

/// The GTAOShader shader definition for ``ShaderPass``.
@MainActor
public struct GTAOShader: Sendable {
    public var name: String
    public var defines: [String: String]
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "GTAOShader",
        defines: [String: String]? = nil,
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = GTAOShader.defaultVertexShader,
        fragmentShader: String = GTAOShader.defaultFragmentShader,
    ) {
        self.name = name
        self.defines =
            defines ?? [
                "PERSPECTIVE_CAMERA": "1",
                "SAMPLES": "16",
                "NORMAL_VECTOR_TYPE": "1",
                "SCREEN_SPACE_RADIUS": "0",
                "SCREEN_SPACE_RADIUS_SCALE": "100.0",
                "SCENE_CLIP_BOX": "0",
            ]
        self.uniforms =
            uniforms ?? [
                "tNormal": Uniform(Texture()),
                "tDepth": Uniform(Texture()),
                "tNoise": Uniform(Texture()),
                "resolution": Uniform(Vector2()),
                "cameraNear": Uniform(CGFloat(0)),
                "cameraFar": Uniform(CGFloat(0)),
                "cameraProjectionMatrix": Uniform(Matrix4()),
                "cameraProjectionMatrixInverse": Uniform(Matrix4()),
                "cameraWorldMatrix": Uniform(Matrix4()),
                "radius": Uniform(CGFloat(0.25)),
                "distanceExponent": Uniform(CGFloat(1)),
                "thickness": Uniform(CGFloat(1)),
                "distanceFallOff": Uniform(CGFloat(1)),
                "scale": Uniform(CGFloat(1)),
                "sceneBoxMin": Uniform(Vector3(-1, -1, -1)),
                "sceneBoxMax": Uniform(Vector3(1, 1, 1)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    public static let defaultVertexShader = #"""
        varying vec2 vUv;

        		void main() {
        			vUv = uv;
        			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        		}
        """#

    public static let defaultFragmentShader = #"""
        precision highp sampler2D;
        varying vec2 vUv;
        		uniform sampler2D tNormal;
        		uniform sampler2D tDepth;
        		uniform sampler2D tNoise;
        		uniform vec2 resolution;
        		uniform float cameraNear;
        		uniform float cameraFar;
        		uniform mat4 cameraProjectionMatrix;
        		uniform mat4 cameraProjectionMatrixInverse;
        		uniform mat4 cameraWorldMatrix;
        		uniform float radius;
        		uniform float distanceExponent;
        		uniform float thickness;
        		uniform float distanceFallOff;
        		uniform float scale;
        		#if SCENE_CLIP_BOX == 1
        			uniform vec3 sceneBoxMin;
        			uniform vec3 sceneBoxMax;
        		#endif

        		#include <common>
        		#include <packing>

        		#ifndef FRAGMENT_OUTPUT
        		#define FRAGMENT_OUTPUT vec4(vec3(ao), 1.)
        		#endif

        		vec3 getViewPosition( const in vec2 screenPosition, const in float depth ) {
        			#ifdef USE_REVERSED_DEPTH_BUFFER
        				vec4 clipSpacePosition = vec4( vec2( screenPosition ) * 2.0 - 1.0, depth, 1.0 );
        			#else
        				vec4 clipSpacePosition = vec4( vec3( screenPosition, depth ) * 2.0 - 1.0, 1.0 );
        			#endif
        			vec4 viewSpacePosition = cameraProjectionMatrixInverse * clipSpacePosition;
        			return viewSpacePosition.xyz / viewSpacePosition.w;
        		}

        		float getDepth(const vec2 uv) {
        			return textureLod(tDepth, uv.xy, 0.0).r;
        		}

        		float fetchDepth(const ivec2 uv) {
        			return texelFetch(tDepth, uv.xy, 0).r;
        		}

        		float getViewZ(const in float depth) {
        			#if PERSPECTIVE_CAMERA == 1
        				return perspectiveDepthToViewZ(depth, cameraNear, cameraFar);
        			#else
        				return orthographicDepthToViewZ(depth, cameraNear, cameraFar);
        			#endif
        		}

        		vec3 computeNormalFromDepth(const vec2 uv) {
        			vec2 size = vec2(textureSize(tDepth, 0));
        			ivec2 p = ivec2(uv * size);
        			float c0 = fetchDepth(p);
        			float l2 = fetchDepth(p - ivec2(2, 0));
        			float l1 = fetchDepth(p - ivec2(1, 0));
        			float r1 = fetchDepth(p + ivec2(1, 0));
        			float r2 = fetchDepth(p + ivec2(2, 0));
        			float b2 = fetchDepth(p - ivec2(0, 2));
        			float b1 = fetchDepth(p - ivec2(0, 1));
        			float t1 = fetchDepth(p + ivec2(0, 1));
        			float t2 = fetchDepth(p + ivec2(0, 2));
        			float dl = abs((2.0 * l1 - l2) - c0);
        			float dr = abs((2.0 * r1 - r2) - c0);
        			float db = abs((2.0 * b1 - b2) - c0);
        			float dt = abs((2.0 * t1 - t2) - c0);
        			vec3 ce = getViewPosition(uv, c0).xyz;
        			vec3 dpdx = (dl < dr) ? ce - getViewPosition((uv - vec2(1.0 / size.x, 0.0)), l1).xyz : -ce + getViewPosition((uv + vec2(1.0 / size.x, 0.0)), r1).xyz;
        			vec3 dpdy = (db < dt) ? ce - getViewPosition((uv - vec2(0.0, 1.0 / size.y)), b1).xyz : -ce + getViewPosition((uv + vec2(0.0, 1.0 / size.y)), t1).xyz;
        			return normalize(cross(dpdx, dpdy));
        		}

        		vec3 getViewNormal(const vec2 uv) {
        			#if NORMAL_VECTOR_TYPE == 2
        				return normalize(textureLod(tNormal, uv, 0.).rgb);
        			#elif NORMAL_VECTOR_TYPE == 1
        				return unpackRGBToNormal(textureLod(tNormal, uv, 0.).rgb);
        			#else
        				return computeNormalFromDepth(uv);
        			#endif
        		}

        		vec3 getSceneUvAndDepth(vec3 sampleViewPos) {
        			vec4 sampleClipPos = cameraProjectionMatrix * vec4(sampleViewPos, 1.);
        			vec2 sampleUv = sampleClipPos.xy / sampleClipPos.w * 0.5 + 0.5;
        			float sampleSceneDepth = getDepth(sampleUv);
        			return vec3(sampleUv, sampleSceneDepth);
        		}

        		void main() {
        			float depth = getDepth(vUv.xy);

        			#ifdef USE_REVERSED_DEPTH_BUFFER
        				if (depth <= 0.0) {
        					discard;
        					return;
        				}
        			#else
        				if (depth >= 1.0) {
        					discard;
        					return;
        				}
        			#endif
        			
        			vec3 viewPos = getViewPosition(vUv, depth);
        			vec3 viewNormal = getViewNormal(vUv);

        			float radiusToUse = radius;
        			float distanceFalloffToUse = thickness;
        			#if SCREEN_SPACE_RADIUS == 1
        				float radiusScale = getViewPosition(vec2(0.5 + float(SCREEN_SPACE_RADIUS_SCALE) / resolution.x, 0.0), depth).x;
        				radiusToUse *= radiusScale;
        				distanceFalloffToUse *= radiusScale;
        			#endif

        			#if SCENE_CLIP_BOX == 1
        				vec3 worldPos = (cameraWorldMatrix * vec4(viewPos, 1.0)).xyz;
        				float boxDistance = length(max(vec3(0.0), max(sceneBoxMin - worldPos, worldPos - sceneBoxMax)));
        				if (boxDistance > radiusToUse) {
        					discard;
        					return;
        				}
        			#endif

        			vec2 noiseResolution = vec2(textureSize(tNoise, 0));
        			vec2 noiseUv = vUv * resolution / noiseResolution;
        			vec4 noiseTexel = textureLod(tNoise, noiseUv, 0.0);
        			vec3 randomVec = noiseTexel.xyz * 2.0 - 1.0;
        			vec3 tangent = normalize(vec3(randomVec.xy, 0.));
        			vec3 bitangent = vec3(-tangent.y, tangent.x, 0.);
        			mat3 kernelMatrix = mat3(tangent, bitangent, vec3(0., 0., 1.));

        			const int DIRECTIONS = SAMPLES < 30 ? 3 : 5;
        			const int STEPS = (SAMPLES + DIRECTIONS - 1) / DIRECTIONS;
        			float ao = 0.0;
        			for (int i = 0; i < DIRECTIONS; ++i) {

        				float angle = float(i) / float(DIRECTIONS) * PI;
        				vec4 sampleDir = vec4(cos(angle), sin(angle), 0., 0.5 + 0.5 * noiseTexel.w);
        				sampleDir.xyz = normalize(kernelMatrix * sampleDir.xyz);

        				#if PERSPECTIVE_CAMERA == 1
        					vec3 viewDir = normalize(-viewPos.xyz);
        				#else
        					vec3 viewDir = vec3(0., 0., 1.);
        				#endif
        				vec3 sliceBitangent = normalize(cross(sampleDir.xyz, viewDir));
        				vec3 sliceTangent = cross(sliceBitangent, viewDir);
        				vec3 normalInSlice = normalize(viewNormal - sliceBitangent * dot(viewNormal, sliceBitangent));

        				vec3 tangentToNormalInSlice = cross(normalInSlice, sliceBitangent);
        				vec2 cosHorizons = vec2(dot(viewDir, tangentToNormalInSlice), dot(viewDir, -tangentToNormalInSlice));

        				for (int j = 0; j < STEPS; ++j) {
        					vec3 sampleViewOffset = sampleDir.xyz * radiusToUse * sampleDir.w * pow(float(j + 1) / float(STEPS), distanceExponent);

        					vec3 sampleSceneUvDepth = getSceneUvAndDepth(viewPos + sampleViewOffset);
        					vec3 sampleSceneViewPos = getViewPosition(sampleSceneUvDepth.xy, sampleSceneUvDepth.z);
        					vec3 viewDelta = sampleSceneViewPos - viewPos;
        					if (abs(viewDelta.z) < thickness) {
        						float sampleCosHorizon = dot(viewDir, normalize(viewDelta));
        						cosHorizons.x += max(0., (sampleCosHorizon - cosHorizons.x) * mix(1., 2. / float(j + 2), distanceFallOff));
        					}

        					sampleSceneUvDepth = getSceneUvAndDepth(viewPos - sampleViewOffset);
        					sampleSceneViewPos = getViewPosition(sampleSceneUvDepth.xy, sampleSceneUvDepth.z);
        					viewDelta = sampleSceneViewPos - viewPos;
        					if (abs(viewDelta.z) < thickness) {
        						float sampleCosHorizon = dot(viewDir, normalize(viewDelta));
        						cosHorizons.y += max(0., (sampleCosHorizon - cosHorizons.y) * mix(1., 2. / float(j + 2), distanceFallOff));
        					}
        				}

        				vec2 sinHorizons = sqrt(1. - cosHorizons * cosHorizons);
        				float nx = dot(normalInSlice, sliceTangent);
        				float ny = dot(normalInSlice, viewDir);
        				float nxb = 1. / 2. * (acos(cosHorizons.y) - acos(cosHorizons.x) + sinHorizons.x * cosHorizons.x - sinHorizons.y * cosHorizons.y);
        				float nyb = 1. / 2. * (2. - cosHorizons.x * cosHorizons.x - cosHorizons.y * cosHorizons.y);
        				float occlusion = nx * nxb + ny * nyb;
        				ao += occlusion;
        			}

        			ao = clamp(ao / float(DIRECTIONS), 0., 1.);
        		#if SCENE_CLIP_BOX == 1
        			ao = mix(ao, 1., smoothstep(0., radiusToUse, boxDistance));
        		#endif
        			ao = pow(ao, scale);

        			gl_FragColor = FRAGMENT_OUTPUT;
        		}
        """#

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

/// The GTAODepthShader shader definition for ``ShaderPass``.
@MainActor
public struct GTAODepthShader: Sendable {
    public var name: String
    public var defines: [String: String]
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "GTAODepthShader",
        defines: [String: String]? = nil,
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = GTAODepthShader.defaultVertexShader,
        fragmentShader: String = GTAODepthShader.defaultFragmentShader,
    ) {
        self.name = name
        self.defines =
            defines ?? [
                "PERSPECTIVE_CAMERA": "1"
            ]
        self.uniforms =
            uniforms ?? [
                "tDepth": Uniform(Texture()),
                "cameraNear": Uniform(CGFloat(0)),
                "cameraFar": Uniform(CGFloat(0)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    public static let defaultVertexShader = #"""
        varying vec2 vUv;

        		void main() {
        			vUv = uv;
        			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        		}
        """#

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

/// The GTAOBlendShader shader definition for ``ShaderPass``.
@MainActor
public struct GTAOBlendShader: Sendable {
    public var name: String
    public var defines: [String: String]
    public var uniforms: [String: Uniform]
    public var vertexShader: String
    public var fragmentShader: String

    public init(
        name: String = "GTAOBlendShader",
        defines: [String: String]? = nil,
        uniforms: [String: Uniform]? = nil,
        vertexShader: String = GTAOBlendShader.defaultVertexShader,
        fragmentShader: String = GTAOBlendShader.defaultFragmentShader,
    ) {
        self.name = name
        self.defines = defines ?? [:]
        self.uniforms =
            uniforms ?? [
                "tDiffuse": Uniform(Texture()),
                "intensity": Uniform(CGFloat(1.0)),
            ]
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
    }

    public static let defaultVertexShader = #"""
        varying vec2 vUv;

        		void main() {
        			vUv = uv;
        			gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
        		}
        """#

    public static let defaultFragmentShader = #"""
        uniform float intensity;
        		uniform sampler2D tDiffuse;
        		varying vec2 vUv;

        		void main() {
        			vec4 texel = texture2D( tDiffuse, vUv );
        			gl_FragColor = vec4(mix(vec3(1.), texel.rgb, intensity), texel.a);
        		}
        """#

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

/// Generates a repeat-wrapped noise texture from a magic square angle sequence.
///
/// ```js
/// const noise = generateMagicSquareNoise( 5 );
/// ```
///
/// ```swift
/// let noise = generateMagicSquareNoise(size: 5)
/// ```
@MainActor
public func generateMagicSquareNoise(size: Int = 5) -> DataTexture {
    let noiseSize = size % 2 == 0 ? size + 1 : size
    let noiseSquareSize = noiseSize * noiseSize
    var magicSquare = [Int](repeating: 0, count: noiseSquareSize)
    var i = noiseSize / 2
    var j = noiseSize - 1
    var num = 1
    while num <= noiseSquareSize {
        if i == -1 && j == noiseSize {
            j = noiseSize - 2
            i = 0
        } else {
            if j == noiseSize { j = 0 }
            if i < 0 { i = noiseSize - 1 }
        }
        let index = i * noiseSize + j
        if magicSquare[index] != 0 {
            j -= 2
            i += 1
            continue
        }
        magicSquare[index] = num
        num += 1
        j += 1
        i -= 1
    }
    var data = [CGFloat](repeating: 0, count: noiseSquareSize * 4)
    for index in 0..<noiseSquareSize {
        let angle = 2 * CGFloat.pi * CGFloat(magicSquare[index]) / CGFloat(noiseSquareSize)
        let x = cos(angle)
        let y = sin(angle)
        data[index * 4] = (x * 0.5 + 0.5) * 255
        data[index * 4 + 1] = (y * 0.5 + 0.5) * 255
        data[index * 4 + 2] = 127
        data[index * 4 + 3] = 255
    }
    let texture = DataTexture(
        TypedArray(data, kind: .uint8),
        noiseSize,
        noiseSize,
        RGBAFormat,
        UnsignedByteType,
        UVMapping,
        RepeatWrapping,
        RepeatWrapping,
    )
    texture.needsUpdate = true
    return texture
}
