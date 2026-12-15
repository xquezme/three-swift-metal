---
title: "TSWNodeBuilder"
sidebar_label: "TSWNodeBuilder"
description: "Public class TSWNodeBuilder in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeBuilder: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
public init(material: TSWMaterial?, geometry: TSWGeometry?)
```

## Properties

### material

```swift title="Declaration"
@objc public var material: TSWMaterial?
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry?
```

### shaderStage

```swift title="Declaration"
@objc public var shaderStage: String
```

### buildStage

```swift title="Declaration"
@objc public var buildStage: String
```

### errors

```swift title="Declaration"
@objc public var errors: [TSWNodeError]
```

### codeLines

```swift title="Declaration"
@objc public var codeLines: [String]
```

### hasColorAttribute

```swift title="Declaration"
@objc public var hasColorAttribute: Bool
```

### scene

```swift title="Declaration"
@objc public var scene: TSWObject3D?
```

### camera

```swift title="Declaration"
@objc public var camera: TSWObject3D?
```

### fogNode

```swift title="Declaration"
@objc public var fogNode: TSWNode?
```

### environmentNode

```swift title="Declaration"
@objc public var environmentNode: TSWNode?
```

### lightsNode

```swift title="Declaration"
@objc public var lightsNode: TSWNode?
```

### context

```swift title="Declaration"
@objc public var context: TSWWebGLNodeBuilderContext
```

### uniforms

```swift title="Declaration"
@objc public var uniforms: TSWWebGLNodeBuilderUniforms
```

### uniformGroups

```swift title="Declaration"
@objc public var uniformGroups: [String: TSWWebGLNodeBuilderUniformGroup]
```

### updateNodes

```swift title="Declaration"
@objc public var updateNodes: [TSWNode]
```

### updateBeforeNodes

```swift title="Declaration"
@objc public var updateBeforeNodes: [TSWNode]
```

### bufferAttributes

```swift title="Declaration"
@objc public var bufferAttributes: [TSWWebGLNodeBufferAttribute]
```

### program

```swift title="Declaration"
@objc public var program: TSWNodeShaderProgram?
```

### programWrapper

```swift title="Declaration"
@objc public var programWrapper: TSWWebGLNodeProgram?
```

### outputNode

```swift title="Declaration"
@objc public var outputNode: TSWNode?
```

### metalSource

```swift title="Declaration"
@objc public var metalSource: String
```

### vertexShader

```swift title="Declaration"
@objc public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
@objc public var fragmentShader: String
```

## Methods

### mslType

```swift title="Declaration"
@objc public func mslType(_ type: String) -> String?
```

### getTypeLength

```swift title="Declaration"
@objc public func getTypeLength(_ type: String) -> Int
```

### isVector

```swift title="Declaration"
@objc public func isVector(_ type: String) -> Bool
```

### isMatrix

```swift title="Declaration"
@objc public func isMatrix(_ type: String) -> Bool
```

### isScalar

```swift title="Declaration"
@objc public func isScalar(_ type: String) -> Bool
```

### getComponentType

```swift title="Declaration"
@objc public func getComponentType(_ type: String) -> String
```

### getVectorType

```swift title="Declaration"
@objc public func getVectorType(_ type: String) -> String
```

### changeComponentType

```swift title="Declaration"
@objc(changeComponentType:componentType:) public func changeComponentType(
    _ type: String,
    _ componentType: String,
) -> String
```

### getElementType

```swift title="Declaration"
@objc public func getElementType(_ type: String) -> String
```

### format

```swift title="Declaration"
@objc(formatSnippet:from:to:) public func format(_ snippet: String, from: String, to: String?) -> String
```

### floatLiteral

```swift title="Declaration"
@objc public func floatLiteral(_ value: CGFloat) -> String
```

### generateConst

```swift title="Declaration"
@objc public func generateConst(_ type: String) -> String
```

### generateConst (2)

```swift title="Declaration"
@objc(generateConstType:value:) public func generateConst(_ type: String, value: Any?) -> String
```

### recordError

```swift title="Declaration"
@objc(recordError:) public func recordError(_ message: String)
```

### addLine

```swift title="Declaration"
@objc(addLine:) public func addLine(_ code: String)
```

### hasGeometryAttribute

```swift title="Declaration"
@objc(hasGeometryAttribute:) public func hasGeometryAttribute(_ name: String) -> Bool
```

### builtinUniform

```swift title="Declaration"
@objc(builtinUniformName:type:) public func builtinUniform(_ name: String, type: String) -> String
```

### registerUniform

```swift title="Declaration"
@objc(registerUniform:) public func registerUniform(_ node: TSWUniformNode) -> String
```

### attributeSnippet

```swift title="Declaration"
@objc(attributeSnippetName:type:) public func attributeSnippet(_ name: String, type: String) -> String
```

### sanitizeIdentifier

```swift title="Declaration"
@objc public func sanitizeIdentifier(_ name: String) -> String
```

### propertyName

```swift title="Declaration"
@objc(propertyName:type:) public func propertyName(_ name: String, type: String) -> String
```

### build

```swift title="Declaration"
@objc(buildNode:outputType:) public func build(_ node: TSWNode, _ outputType: String?) -> String
```

### build (2)

```swift title="Declaration"
@objc public func build() -> TSWNodeShaderProgram?
```

### addNode

```swift title="Declaration"
@objc(addNode:) public func addNode(_ node: TSWNode)
```

### registerBufferAttribute

```swift title="Declaration"
@objc(registerBufferAttribute:) public func registerBufferAttribute(_ node: TSWBufferAttributeNode)
```

### getUniformBufferName

```swift title="Declaration"
public func getUniformBufferName(_ uniform: TSWWebGLNodeBuilderUniform, _ shaderStage: String) -> String
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

