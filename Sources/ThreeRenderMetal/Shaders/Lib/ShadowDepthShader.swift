/// Depth-only MSL vertex shader used to render shadow map casters.
enum ShadowDepthShader {
    /// The MSL source for the depth-only shadow vertex shader.
    static let source = """
        #include <three:common>

        struct ThreeShadowDrawUniforms {
            float4x4 viewProjection;
        };

        struct ThreeShadowDepthVertexIn {
            float3 position [[attribute(0)]];
        #if defined( USE_INSTANCING )
            float4 instanceMatrix0 [[attribute(6)]];
            float4 instanceMatrix1 [[attribute(7)]];
            float4 instanceMatrix2 [[attribute(8)]];
            float4 instanceMatrix3 [[attribute(9)]];
        #endif
        };

        struct ThreeShadowDepthVertexOut {
            float4 position [[position]];
        };

        vertex ThreeShadowDepthVertexOut shadow_depth_vert(
            ThreeShadowDepthVertexIn in [[stage_in]],
            constant ThreeShadowDrawUniforms &uniforms [[buffer(0)]]
        ) {
            float4 objectPosition = float4( in.position, 1.0f );
        #if defined( USE_INSTANCING )
            float4x4 instanceMatrix = float4x4(
                in.instanceMatrix0,
                in.instanceMatrix1,
                in.instanceMatrix2,
                in.instanceMatrix3
            );
            objectPosition = instanceMatrix * objectPosition;
        #endif
            ThreeShadowDepthVertexOut out;
            out.position = uniforms.viewProjection * objectPosition;
            return out;
        }
        """

    /// Assembles the shadow depth shader source with optional per-instance transform support.
    static func make(defines: [String: String] = [:]) throws -> String {
        try ShaderAssembler().assemble(source: source, defines: defines)
    }
}
