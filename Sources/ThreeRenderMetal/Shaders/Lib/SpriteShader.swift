/// Built-in MSL shader for `SpriteMaterial`, mirroring Three.js `ShaderLib.sprite`.
///
/// Supported defines: `USE_MAP`, `USE_SIZEATTENUATION`, `USE_ALPHATEST`, `USE_FOG` (plus
/// `FOG_EXP2`), `TONE_MAPPING` with all renderer tone mapping mode defines, and
/// `SRGB_TRANSFER`.
///
/// The vertex function generates a four-vertex triangle strip from `[[vertex_id]]` and applies
/// the sprite center, material rotation, and world scale from the model matrix. Without
/// `USE_SIZEATTENUATION`, perspective cameras scale the billboard by its view depth so the
/// sprite keeps a constant screen size, as in Three.js. `SpriteMaterial.alphaMap` and vertex
/// colors are not implemented yet.
enum SpriteShader {
    /// The sprite shader templates and function names.
    static let shader = BuiltinShader(
        vertex: vertexTemplate,
        fragment: fragmentTemplate,
        vertexFunction: "sprite_vert",
        fragmentFunction: "sprite_frag",
    )

    /// Assembles the sprite shader source with sorted defines injected by `ShaderAssembler`.
    static func make(defines: [String: String] = [:]) throws -> String {
        var chunks = ShaderChunks.chunks
        if defines["USE_MAP"] == nil {
            chunks["map_pars_fragment"] = ""
        }
        return try ShaderAssembler(chunks: chunks).assemble(
            source: shader.source,
            defines: defines,
        )
    }

    private static let vertexTemplate = """
        #include <three:common>
        #include <three:spriteUniforms>

        struct ThreeSpriteVertexOut {
            float4 position [[position]];
        #include <three:uv_pars_vertex>
        #include <three:fog_pars_vertex>
        };

        vertex ThreeSpriteVertexOut sprite_vert(
            uint vertexID [[vertex_id]],
            constant ThreeSpriteUniforms &uniforms [[buffer(0)]]
        ) {
            float2 corner = float2(
                ( vertexID == 1u || vertexID == 3u ) ? 0.5f : -0.5f,
                ( vertexID == 2u || vertexID == 3u ) ? 0.5f : -0.5f
            );
            float2 uv = corner + float2( 0.5f );

            ThreeSpriteVertexOut out;
        #include <three:uv_vertex>

            float4 mvPosition = uniforms.modelViewMatrix[ 3 ];
            float2 scale = float2(
                length( uniforms.modelMatrix[ 0 ].xyz ),
                length( uniforms.modelMatrix[ 1 ].xyz )
            );
        #ifndef USE_SIZEATTENUATION
            if ( isPerspectiveMatrix( uniforms.projectionMatrix ) ) {
                scale = scale * ( - mvPosition.z );
            }
        #endif
            float2 alignedPosition = ( corner - ( uniforms.center - float2( 0.5f ) ) ) * scale;
            float sinRotation = sin( uniforms.rotation );
            float cosRotation = cos( uniforms.rotation );
            float2 rotatedPosition = float2(
                cosRotation * alignedPosition.x - sinRotation * alignedPosition.y,
                sinRotation * alignedPosition.x + cosRotation * alignedPosition.y
            );
            mvPosition.x += rotatedPosition.x;
            mvPosition.y += rotatedPosition.y;
            out.position = uniforms.projectionMatrix * mvPosition;
        #include <three:fog_vertex>
            return out;
        }
        """

    private static let fragmentTemplate = """
        #include <three:common>
        #include <three:spriteUniforms>
        #include <three:colorspace_pars_fragment>
        #include <three:tonemapping_pars_fragment>
        #include <three:alphatest_pars_fragment>

        struct ThreeSpriteFragmentIn {
            float4 position [[position]];
        #include <three:uv_pars_fragment>
        #include <three:fog_pars_fragment>
        };

        fragment float4 sprite_frag(
            ThreeSpriteFragmentIn in [[stage_in]],
            constant ThreeSpriteUniforms &uniforms [[buffer(0)]]
            #include <three:map_pars_fragment>
        ) {
            float4 diffuseColor = float4( uniforms.color.rgb, uniforms.opacity );
        #include <three:map_fragment>
        #include <three:alphatest_fragment>

            float3 outgoingLight = diffuseColor.rgb;
            float4 fragColor;
        #include <three:opaque_fragment>
        #include <three:tonemapping_fragment>
        #include <three:colorspace_fragment>
        #include <three:fog_fragment>
            return fragColor;
        }
        """
}
