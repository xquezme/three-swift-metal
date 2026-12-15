// Three.js unit suites and native-equivalent notes.
//
// All Three.js TSL math, color, color-space, conversion, adjustment, blend, tone-mapping,
// BRDF, BSDF/lighting, bit, packing, procedural, depth, irradiance, curve, rotate, sinc,
// utils, viewport texture, material instance, material library, observer, compute, storage,
// barrier, atomic, subgroup, and GTAO suites are covered by native Swift Testing suites.
//
// Native-equivalent limits:
//
// Compute and subgroup:
// - Compute function arguments inline into the kernel, including nested functions that
//   access storage buffers. Mismatched argument counts report a build error.
// - The CPU reference interpreter covers loops, nested functions, matrices, structs, and
//   divergent barrier/subgroup scheduling for the migrated suites. Native-code `FunctionNode`
//   functions are unsupported; barriers and subgroups inside nested function bodies are
//   rejected; subgroup operations in loop/if conditions are unsupported; recursion depth is
//   capped at 64 and loop iterations at 1,000,000; matrix storage buffers use tightly packed
//   elements.
// - ComputeNode dispatch supports explicit `MetalRenderer.compute(_:)` / `computeAsync(_:)`
//   calls and automatic render-frame dispatch through `scheduledComputeNodes` or node frame
//   updates.
// - Objective-C compute execution is synchronous.
//
// NodeMaterialInstance:
// - Swift requires the non-throwing required initializer inherited from `Material`.
//   `NodeMaterialInstance()` is unavailable at compile time. The required initializer
//   creates a placeholder node material when called through the `Material.Type` metatype.
//   `try NodeMaterialInstance.create()` and `try NodeMaterialInstance(_:)` throw
//   `NodeMaterialInstanceError.requiresNodeMaterial` for absent or non-node materials.
// - Read-only node properties reject assignment at compile time rather than throwing at
//   runtime.
//
// GTAOPass:
// - External depth/normal GBuffer construction, input switching, internal target lifecycle,
//   GTAO/denoise/preview render path, and the native preview pixel test are covered. The
//   browser DOM preview page itself is not part of the Swift package.
//
// WebGL-only suites:
// - WebGLExtensions is a WebGL-only abstraction. Metal device capabilities are covered by
//   MetalPlatformAndCapabilitiesTests.
