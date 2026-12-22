import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {
}

extension Derivation {
    private enum Effect: String, CaseIterable { case optional, result, sequential }
    private struct Names {
        let mapped: String
        let failure: String
    }

    private static func expression(_ type: Algebra.Shape.Syntax.Expression, value: String, parameter: String, effect: Effect, names: Names) throws(Algebra.Shape.Failure) -> String {
        return try Algebra.Shape.Syntax.Traversal.interpret(
            type,
            value: value,
            parameter: parameter,
            constant: { shape, value in
                let target = shape.spelling(replacing: [parameter: names.mapped])
                switch effect {
                case .optional: return "Swift::Optional<\(target)>.some(\(value))"
                case .result: return "Swift::Result<\(target), \(names.failure)>.success(\(value))"
                case .sequential: return value
                }
            },
            transform: { "\(effect == .sequential ? "try await " : "")transform(\($0))" },
            collection: { _, value, binding, body in
                "\(effect == .sequential ? "try await " : "")Functor::Functor.Traversal.\(effect.rawValue)(\(value), { \(binding)\(effect == .sequential ? " async throws(\(names.failure))" : "") in \(body) })"
            },
            product: { shape, coordinates, depth in
                let target = shape.spelling(replacing: [parameter: names.mapped])
                let parts = coordinates.map { $0.1 }
                let bound = parts.indices.map { "part\(depth)_\($0)" }
                func tuple(_ values: [String]) -> String {
                    "("
                        + zip(coordinates, values).map { coordinate, value in
                            (coordinate.0.map { $0 == "_" ? "" : "\(Algebra.Shape.Syntax.Member.unescaped($0)): " } ?? "") + value
                        }.joined(separator: ", ") + ")"
                }
                switch effect {
                case .optional:
                    return "({ () -> \(target)? in " + parts.enumerated().map { "guard let \(bound[$0.offset]) = \($0.element) else { return nil }" }.joined(separator: "\n")
                        + "\nreturn .some(\(tuple(bound))) })()"

                case .result:
                    return "Swift::Result<\(target), \(names.failure)> { () throws(\(names.failure)) in "
                        + parts.enumerated().map { "let \(bound[$0.offset]) = try (\($0.element)).get()" }.joined(separator: "\n")
                        + "\nreturn \(tuple(bound)) }"

                case .sequential: return tuple(parts)
                }
            }
        )
    }

    static func members(of declaration: some DeclGroupSyntax) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        let parameter: String
        let name: String
        let access = Algebra.Shape.Syntax.Recursion.access(of: declaration)
        let fields: [(label: String?, value: String, type: Algebra.Shape.Syntax.Expression, recursive: Bool)]
        let enumeration: EnumDeclSyntax?
        if let structure = declaration.as(StructDeclSyntax.self) {
            let shape = try Algebra.Shape.Syntax.Product(structure, arity: 1)
            parameter = shape.parameters[0]
            name = structure.name.text
            enumeration = nil
            fields = shape.properties.fields.enumerated().map {
                let member = Algebra.Shape.Syntax.Member.unescaped($0.element.name)
                return (label: member, value: "self.\(member)", type: shape.fields[$0.offset], recursive: false)
            }
        } else if let value = declaration.as(EnumDeclSyntax.self), let generics = value.genericParameterClause,
            generics.parameters.count == 1, let first = generics.parameters.first, first.inheritedType == nil, value.genericWhereClause == nil
        {
            try Algebra.Shape.Syntax.Recursion.validate(value)
            parameter = first.name.text
            name = value.name.text
            enumeration = value
            fields = []
        } else {
            throw Algebra.Shape.Failure("@Traversable requires a struct or enum with one unconstrained parameter")
        }
        let names = Names(
            mapped: Algebra.Shape.Syntax.Member.unused("Mapped", in: declaration),
            failure: Algebra.Shape.Syntax.Member.unused("Failure", in: declaration)
        )
        let target = "\(name)<\(names.mapped)>"
        var declarations: [DeclSyntax] = []
        for effect in Effect.allCases {
            func body(_ fields: [(label: String?, value: String, type: Algebra.Shape.Syntax.Expression, recursive: Bool)], constructor: String) throws(Algebra.Shape.Failure) -> String {
                var expressions: [String] = []
                for field in fields {
                    if field.recursive {
                        let call = "\(field.value).traverse\(effect.rawValue.prefix(1).uppercased())\(effect.rawValue.dropFirst())(transform)"
                        expressions.append(effect == .sequential ? "try await \(call)" : call)
                    } else {
                        expressions.append(try expression(field.type, value: field.value, parameter: parameter, effect: effect, names: names))
                    }
                }
                let result =
                    constructor
                    + (fields.isEmpty && constructor.hasPrefix(".")
                        ? ""
                        : "("
                            + fields.enumerated().map { index, field in
                                (field.label.map { "\($0): " } ?? "") + "field\(index)"
                            }.joined(separator: ", ") + ")")
                let annotations = fields.map { field in
                    ["Void", "()", "Swift.Void"].contains(field.type.spelling(replacing: [:])) ? ": Void" : ""
                }
                switch effect {
                case .optional:
                    return expressions.enumerated().map { "guard let field\($0.offset)\(annotations[$0.offset]) = \($0.element) else { return nil }" }.joined(separator: "\n")
                        + "\nreturn .some(\(result))"

                case .result:
                    return "return Swift::Result<\(target), \(names.failure)> { () throws(\(names.failure)) in\n"
                        + expressions.enumerated().map { "let field\($0.offset)\(annotations[$0.offset]) = try (\($0.element)).get()" }.joined(separator: "\n")
                        + "\nreturn \(result)\n}"

                case .sequential:
                    return expressions.enumerated().map { "let field\($0.offset)\(annotations[$0.offset]) = \($0.element)" }.joined(separator: "\n") + "\nreturn \(result)"
                }
            }
            let implementation: String
            if let enumeration {
                var arms: [String] = []
                for item in Algebra.Shape.Syntax.Recursion.elements(of: enumeration) {
                    let element = Algebra.Shape.Syntax.Member.unescaped(item.name.text)
                    let payloads = Algebra.Shape.Syntax.Recursion.parameters(of: item)
                    let labels = payloads.map { Algebra.Shape.Syntax.Recursion.label(of: $0).map(Algebra.Shape.Syntax.Member.unescaped) }
                    let pattern =
                        payloads.isEmpty
                        ? ".\(element)"
                        : "let .\(element)(" + payloads.indices.map { "value\($0)" }.joined(separator: ", ") + ")"
                    let fields = try payloads.enumerated().map { payload throws(Algebra.Shape.Failure) in
                        (
                            label: labels[payload.offset],
                            value: "value\(payload.offset)",
                            type: Algebra.Shape.Syntax.Expression(
                                try Algebra.Shape.Syntax.Member.resolving(payload.element.type, in: enumeration),
                                parameters: [parameter]
                            ),
                            recursive: Algebra.Shape.Syntax.Recursion.isRecursive(payload.element.type, in: enumeration)
                        )
                    }
                    arms.append("case \(pattern):\n" + (try body(fields, constructor: ".\(element)")))
                }
                implementation = "switch self {\n" + arms.joined(separator: "\n") + "\n}"
            } else {
                implementation = try body(fields, constructor: target)
            }
            let method: String
            switch effect {
            case .optional: method = "traverseOptional<\(names.mapped)>(_ transform: (\(parameter)) -> \(names.mapped)?) -> \(target)?"

            case .result:
                method =
                    "traverseResult<\(names.mapped), \(names.failure): Swift::Error>(_ transform: (\(parameter)) -> Swift::Result<\(names.mapped), \(names.failure)>) -> Swift::Result<\(target), \(names.failure)>"

            case .sequential:
                method =
                    "traverseSequential<\(names.mapped), \(names.failure): Swift::Error>(_ transform: nonisolated(nonsending) (\(parameter)) async throws(\(names.failure)) -> \(names.mapped)) async throws(\(names.failure)) -> \(target)"
            }
            declarations.append(DeclSyntax(stringLiteral: "\(access)func \(method) {\n\(implementation)\n}"))
        }
        return declarations
    }
}
