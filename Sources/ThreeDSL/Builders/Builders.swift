import ThreeCore
import ThreeMaterials
import ThreeObjects

/// A result builder that collects scene-graph objects into an array of children.
///
/// Layer: `ThreeDSL`.
///
/// ```js
/// const group = new THREE.Group();
/// group.add( meshA );
/// group.add( meshB );
/// ```
///
/// ```swift
/// let group = Group {
///     meshA
///     meshB
/// }
/// ```
@MainActor
@resultBuilder
public enum ObjectBuilder {
    /// Combines the objects produced by a block into a single child array.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildBlock(_ components: [Object3D]...) -> [Object3D] {
        components.flatMap { $0 }
    }

    /// Accepts a single scene-graph object.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: Object3D) -> [Object3D] {
        [expression]
    }

    /// Accepts an array of scene-graph objects.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: [Object3D]) -> [Object3D] {
        expression
    }

    /// Accepts an optional scene-graph object.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: Object3D?) -> [Object3D] {
        expression.map { [$0] } ?? []
    }

    /// Handles `if` statements without an `else` branch.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildOptional(_ component: [Object3D]?) -> [Object3D] {
        component ?? []
    }

    /// Handles the `if` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(first component: [Object3D]) -> [Object3D] {
        component
    }

    /// Handles the `else` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(second component: [Object3D]) -> [Object3D] {
        component
    }

    /// Flattens the results of a loop.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildArray(_ components: [[Object3D]]) -> [Object3D] {
        components.flatMap { $0 }
    }

    /// Handles availability-checked blocks.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildLimitedAvailability(_ component: [Object3D]) -> [Object3D] {
        component
    }

    /// Produces the final child array for the block.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildFinalResult(_ component: [Object3D]) -> [Object3D] {
        component
    }
}

/// A result builder for the children of a `Scene`.
///
/// Layer: `ThreeDSL`.
@MainActor
@resultBuilder
public enum SceneBuilder {
    /// Combines the objects produced by a block into a single child array.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildBlock(_ components: [Object3D]...) -> [Object3D] {
        components.flatMap { $0 }
    }

    /// Accepts a single scene-graph object.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: Object3D) -> [Object3D] {
        ObjectBuilder.buildExpression(expression)
    }

    /// Accepts an array of scene-graph objects.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: [Object3D]) -> [Object3D] {
        ObjectBuilder.buildExpression(expression)
    }

    /// Accepts an optional scene-graph object.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ expression: Object3D?) -> [Object3D] {
        ObjectBuilder.buildExpression(expression)
    }

    /// Handles `if` statements without an `else` branch.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildOptional(_ component: [Object3D]?) -> [Object3D] {
        ObjectBuilder.buildOptional(component)
    }

    /// Handles the `if` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(first component: [Object3D]) -> [Object3D] {
        ObjectBuilder.buildEither(first: component)
    }

    /// Handles the `else` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(second component: [Object3D]) -> [Object3D] {
        ObjectBuilder.buildEither(second: component)
    }

    /// Flattens the results of a loop.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildArray(_ components: [[Object3D]]) -> [Object3D] {
        ObjectBuilder.buildArray(components)
    }

    /// Handles availability-checked blocks.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildLimitedAvailability(_ component: [Object3D]) -> [Object3D] {
        ObjectBuilder.buildLimitedAvailability(component)
    }

    /// Produces the final child array for the block.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildFinalResult(_ component: [Object3D]) -> [Object3D] {
        ObjectBuilder.buildFinalResult(component)
    }
}

/// A result builder that produces a single material.
///
/// Layer: `ThreeDSL`.
///
/// ```js
/// const material = new THREE.MeshStandardMaterial( { color: 0x00ff00 } );
/// ```
///
/// ```swift
/// let mesh = Mesh(geometry: .box()) {
///     .standard(color: 0x00ff00)
/// }
/// ```
@MainActor
@resultBuilder
public enum MaterialBuilder {
    /// Produces the material from the block.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildBlock(_ material: Material) -> Material {
        material
    }

    /// Accepts a material expression.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ material: Material) -> Material {
        material
    }
}

/// A result builder that collects materials into an array.
///
/// Layer: `ThreeDSL`.
///
/// ```js
/// const materials = [
///   new THREE.MeshBasicMaterial( { color: 0xff0000 } ),
///   new THREE.MeshBasicMaterial( { color: 0x0000ff } )
/// ];
/// ```
///
/// ```swift
/// let materials = Material.array {
///     Material.basic(color: 0xff0000)
///     Material.basic(color: 0x0000ff)
/// }
/// ```
@MainActor
@resultBuilder
public enum MaterialArrayBuilder {
    /// Combines the materials produced by a block into a single array.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildBlock(_ components: [Material]...) -> [Material] {
        components.flatMap { $0 }
    }

    /// Accepts a single material.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ material: Material) -> [Material] {
        [material]
    }

    /// Accepts an array of materials.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildExpression(_ materials: [Material]) -> [Material] {
        materials
    }

    /// Handles `if` statements without an `else` branch.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildOptional(_ component: [Material]?) -> [Material] {
        component ?? []
    }

    /// Handles the `if` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(first component: [Material]) -> [Material] {
        component
    }

    /// Handles the `else` branch of an `if`/`else` statement.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildEither(second component: [Material]) -> [Material] {
        component
    }

    /// Flattens the results of a loop.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildArray(_ components: [[Material]]) -> [Material] {
        components.flatMap { $0 }
    }

    /// Handles availability-checked blocks.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildLimitedAvailability(_ component: [Material]) -> [Material] {
        component
    }

    /// Produces the final material array for the block.
    ///
    /// Layer: `ThreeDSL`.
    public static func buildFinalResult(_ component: [Material]) -> [Material] {
        component
    }
}

@MainActor
extension Scene {
    /// Creates a scene populated with the objects built by a result builder.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const scene = new THREE.Scene();
    /// scene.add( mesh );
    /// ```
    ///
    /// ```swift
    /// let scene = Scene {
    ///     mesh
    /// }
    /// ```
    public convenience init(@SceneBuilder _ content: () -> [Object3D]) {
        self.init()
        for child in content() {
            add(child)
        }
    }
}

@MainActor
extension Group {
    /// Creates a group populated with the objects built by a result builder.
    ///
    /// Layer: `ThreeDSL`.
    ///
    /// ```js
    /// const group = new THREE.Group();
    /// group.add( meshA );
    /// group.add( meshB );
    /// ```
    ///
    /// ```swift
    /// let group = Group {
    ///     meshA
    ///     meshB
    /// }
    /// ```
    public convenience init(@ObjectBuilder _ content: () -> [Object3D]) {
        self.init()
        for child in content() {
            add(child)
        }
    }
}
