import ThreeCore
import ThreeTextures

extension BatchedMesh {
    /// Raw per-instance matrix and color arrays backing the batched draw path.
    package struct RenderData {
        package let matrices: TypedArray?
        package let matricesVersion: Int
        package let colors: TypedArray?
        package let colorsVersion: Int
        package let hasColors: Bool
        package let instanceSlotCount: Int
    }

    /// Captures the pooled per-instance matrix and color arrays with their upload versions.
    package var renderData: RenderData {
        RenderData(
            matrices: renderTextureArray(_matricesTexture),
            matricesVersion: _matricesTexture?.version ?? 0,
            colors: renderTextureArray(_colorsTexture),
            colorsVersion: _colorsTexture?.version ?? 0,
            hasColors: _colorsTexture != nil,
            instanceSlotCount: _instanceInfo.count,
        )
    }

    private func renderTextureArray(_ texture: DataTexture?) -> TypedArray? {
        guard let texture, case .typedArray(let data?, _, _, _) = texture.image else { return nil }
        return data
    }
}
