/// A built-in material shader stored as MSL vertex and fragment templates.
struct BuiltinShader: Sendable, Equatable {
    /// The vertex template with `#include <three:chunk>` directives and feature guards.
    let vertex: String

    /// The fragment template with `#include <three:chunk>` directives and feature guards.
    let fragment: String

    /// The vertex function name compiled from `vertex`.
    let vertexFunction: String

    /// The fragment function name compiled from `fragment`.
    let fragmentFunction: String

    /// Both templates joined into one compilable Metal source.
    var source: String {
        vertex + "\n\n" + fragment
    }
}
