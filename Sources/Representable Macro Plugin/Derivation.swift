import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {}

extension Derivation {
    private static func shape(of structure: StructDeclSyntax) throws(Algebra.Shape.Failure) -> (properties: Algebra.Shape.Syntax.Properties, element: String, access: String, labels: [String?]) {
        let properties = Algebra.Shape.Syntax.Properties(structure)
        guard properties.diagnostics.isEmpty else {
            throw Algebra.Shape.Failure(properties.diagnostics.joined(separator: "; "))
        }
        let element: String
        if structure.genericParameterClause != nil {
            element = try Algebra.Shape.Syntax.Product(structure, arity: Cardinal.one, memberwise: .waived).parameters[0]
        } else {
            guard let first = properties.fields.first else {
                throw Algebra.Shape.Failure("@Representable requires an element type; use a generic parameter for an empty product")
            }
            element = first.type.trimmedDescription
        }
        guard properties.fields.allSatisfy({ $0.type.trimmedDescription == element && !(!$0.isMutable && $0.initial != nil) }) else {
            throw Algebra.Shape.Failure("@Representable requires homogeneous stored coordinates without initialized constants")
        }
        let suppressed = structure.inheritanceClause?.inheritedTypes.contains {
            $0.type.trimmedDescription.hasPrefix("~")
        }
        guard suppressed != true else {
            throw Algebra.Shape.Failure("@Representable does not support a type that suppresses `Copyable` or `Escapable`")
        }
        var labels: [String?] = properties.fields.map(\.name)
        if properties.hasCustomInitializer {
            let constructors = structure.memberBlock.members.compactMap { $0.decl.as(InitializerDeclSyntax.self) }
            guard
                let constructor = constructors.first(where: { initializer in
                    let parameters = Array(initializer.signature.parameterClause.parameters)
                    guard initializer.optionalMark == nil, initializer.genericParameterClause == nil,
                        initializer.genericWhereClause == nil, initializer.signature.effectSpecifiers == nil,
                        initializer.attributes.isEmpty, parameters.count == properties.fields.count,
                        let body = initializer.body, body.statements.count == parameters.count
                    else { return false }
                    return zip(zip(properties.fields, parameters), body.statements).allSatisfy { pair, statement in
                        let (field, parameter) = pair
                        return parameter.type.trimmedDescription == field.type.trimmedDescription
                            && parameter.modifiers.isEmpty && parameter.attributes.isEmpty && parameter.ellipsis == nil
                            && statement.tokens(viewMode: .sourceAccurate).map(\.text) == ["self", ".", field.name, "=", (parameter.secondName ?? parameter.firstName).text]
                    }
                })
            else {
                throw Algebra.Shape.Failure("@Representable requires a direct fieldwise initializer; validating or transforming construction needs a manual representation")
            }
            labels = constructor.signature.parameterClause.parameters.map { $0.firstName.text == "_" ? nil : $0.firstName.text }
        }
        guard !properties.fields.contains(where: { ["count", "values"].contains($0.name) }) else {
            throw Algebra.Shape.Failure("@Representable cannot name a coordinate `count` or `values`; the derived members use those names")
        }
        var access = Algebra.Shape.Syntax.Recursion.access(of: structure)
        let isStated = { (field: Algebra.Shape.Syntax.Properties.Field) in
            field.declaration.modifiers.contains { $0.name.text == "public" }
        }
        if access == "public ", structure.genericParameterClause == nil, !properties.fields.allSatisfy(isStated) {
            access = ""
        }
        if structure.modifiers.contains(where: { ["private", "fileprivate"].contains($0.name.text) }) {
            access = "fileprivate "
        }
        return (properties, element, access, labels.map { $0.map(Algebra.Shape.Syntax.Member.unescaped) })
    }

    static func members(of declaration: some DeclGroupSyntax) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        guard let structure = declaration.as(StructDeclSyntax.self) else { throw Algebra.Shape.Failure("@Representable requires a fixed homogeneous product") }
        let shape = try shape(of: structure)
        let parameter = shape.element
        let fields = shape.properties.fields
        let members = fields.map { Algebra.Shape.Syntax.Member.unescaped($0.name) }
        let arms = members.map { "case .\($0): return self.\($0)" }.joined(separator: "\n")
        let arguments = zip(members, shape.labels).map { member, label in "\(label.map { "\($0): " } ?? "")value(.\(member))" }.joined(separator: ", ")
        return [
            DeclSyntax(
                stringLiteral: """
                    \(shape.access)var values: LazyMapCollection<Index.AllCases, \(parameter)> {
                        Index.allCases.lazy.map(self.index)
                    }
                    """
            ),
            DeclSyntax(
                stringLiteral: """
                    \(shape.access)typealias Index = \(indexName(of: structure))
                    """
            ),
            DeclSyntax(
                stringLiteral: """
                    \(shape.access)func index(_ coordinate: Index) -> \(parameter) {
                        \(fields.isEmpty ? "" : "switch coordinate { \(arms) }")
                    }
                    """
            ),
            DeclSyntax(
                stringLiteral: """
                    \(shape.access)static func tabulate(_ value: (Index) -> \(parameter)) -> Self {
                        Self(\(arguments))
                    }
                    """
            ),
        ]
    }
    private static func indexName(of structure: StructDeclSyntax) -> String {
        let name = structure.name.text
        return (name.hasPrefix("`") && name.hasSuffix("`") ? String(name.dropFirst().dropLast()) : name) + "Index"
    }
    static func index(of declaration: some DeclSyntaxProtocol) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        guard let structure = declaration.as(StructDeclSyntax.self) else { throw Algebra.Shape.Failure("@Representable requires a struct") }
        let shape = try shape(of: structure)
        let cases = shape.properties.fields.map { "case \($0.name)" }.joined(separator: "\n")
        return [DeclSyntax(stringLiteral: "@Finite\nnonisolated \(shape.access)enum \(indexName(of: structure)): Finite::Finite.Enumerable, Swift.CaseIterable, Swift.Sendable { \(cases) }")]
    }
}
