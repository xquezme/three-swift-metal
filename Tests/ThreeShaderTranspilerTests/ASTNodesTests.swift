import Foundation
import Testing
import ThreeShaderTranspiler

@MainActor
@Suite("ASTNodes")
struct ASTNodesTests {
    @Test("Links children, parents, and programs")
    func linking() {
        let decl = VariableDeclaration("float", "x", Number(1))
        let body: [ASTNode] = [decl, Return(Accessor("x"))]
        let fn = FunctionDeclaration("float", "main", [FunctionParameter("float", "a")], body)
        let program = Program([fn])
        #expect(decl.parent === fn)
        #expect(fn.parent === program)
        #expect(fn.params.first?.parent === fn)
        #expect(decl.getProgram() === program)
        #expect(decl.getParent().count == 2)
        #expect(decl.getParent().last === program)
        #expect(fn.isFunctionDeclaration)
        #expect(program.isProgram)
        #expect(decl.isVariableDeclaration)
        #expect(decl.isAssignment)
    }

    @Test("Computes assignment and type behavior")
    func expressions() {
        let operatorNode = Operator("+", Number(1), Operator("*", Number(2), Number(3)))
        #expect(operatorNode.isNumericExpression)
        #expect(operatorNode.getType() == "float")
        #expect(Operator("+=", Number(1), Number(2)).isAssignment)
        #expect(Unary("++", Number(1)).isAssignment)
        #expect(Unary("++", Accessor("x")).isAssignment == true)
        #expect(!Unary("++", Accessor("x")).isNumericExpression)
        let call = FunctionCall("vec3", [Number(1), Number(2), Number(3)])
        #expect(call.getType() == "vec3")
        #expect(call.isFunctionCall)
        let accessor = Accessor("position")
        accessor.linker.reference = VariableDeclaration("vec3", "position")
        #expect(accessor.getType() == "vec3")
        let variable = VariableDeclaration("vec3", "position")
        #expect(!variable.isAssignment)
        let assignment = Operator("=", variable, call)
        #expect(assignment.hasAssignment)
        #expect(!Expression(assignment).hasAssignment)
        #expect(Operator("+", Number(1, "int"), Number(2, "int")).getType() == "int")
        #expect(Operator("+", Number(1, "int"), Number(2, "float")).getType() == "float")
        #expect(Operator("+", Number(1, "int"), StringLiteral("x")).getType() == nil)
    }

    @Test("Creates control-flow and element nodes")
    func nodes() {
        let conditional = Conditional(Number(1), [Return(Number(2))])
        conditional.elseConditional = Conditional(nil, [Return(Number(3))])
        #expect(conditional.isConditional)
        let loop = For(
            VariableDeclaration("int", "i", Number(0)),
            Number(1),
            Unary("++", Accessor("i")),
            [Continue()],
        )
        #expect(loop.isFor)
        #expect(loop.body.first?.isContinue == true)
        let whileNode = While(Number(1), [Break()], true)
        #expect(whileNode.isWhile)
        let switchCase = SwitchCase([Return(Number(1))], [Number(0)])
        #expect(switchCase.isSwitchCase)
        #expect(!switchCase.isDefault)
        #expect(SwitchCase([]).isDefault)
        let switchNode = Switch(Number(2), [switchCase])
        #expect(switchNode.isSwitch)
        let structDef = StructDefinition("Light", [StructMember("vec3", "color")])
        #expect(structDef.isStructDefinition)
        #expect(structDef.members.first?.isStructMember == true)
        let elements = AccessorElements(Accessor("data"), [StaticElement("x"), DynamicElement(Number(1))])
        #expect(elements.isAccessorElements)
        #expect(elements.elements.first?.isStaticElement == true)
        #expect(elements.elements.last?.isDynamicElement == true)
        #expect(Comment("note").isComment)
        #expect(Expression(Number(1)).isExpression)
        #expect(Ternary(Number(0), Number(1), Number(2)).isTernary)
        #expect(Discard().isDiscard)
    }
}
