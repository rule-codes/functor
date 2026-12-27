import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {}

extension Derivation {
    static func base(of declaration: EnumDeclSyntax, in lexicalContext: [Syntax]) -> [DeclSyntax] {
        do throws(Algebra.Shape.Failure) { try Algebra.Shape.Syntax.Recursion.validate(declaration, in: lexicalContext) } catch {
            return [parsed("#error(\(String(reflecting: String(describing: error))))")]
        }
        let access = Algebra.Shape.Syntax.Recursion.access(of: declaration, in: lexicalContext)
        let cases = Algebra.Shape.Syntax.Recursion.elements(of: declaration)
            .filter { !Algebra.Shape.Syntax.Recursion.isUnavailable($0) }
        let recursive = Algebra.Shape.Syntax.Member.unused("Recursive", in: declaration)
        let declarations = cases.map { element in
            let parameters = Algebra.Shape.Syntax.Recursion.parameters(of: element).map { parameter in
                let type =
                    Algebra.Shape.Syntax.Recursion.isRecursive(parameter.type, in: declaration)
                    ? recursive
                    : Qualification(declaration.name).rewrite(parameter.type).trimmedDescription
                guard let label = Algebra.Shape.Syntax.Recursion.label(of: parameter) else { return type }
                return "\(label): \(type)"
            }.joined(separator: ", ")
            let line =
                parameters.isEmpty
                ? "case \(element.name.text)"
                : "case \(element.name.text)(\(parameters))"
            return (Algebra.Shape.Syntax.Recursion.introductions(of: element) + [line]).joined(separator: "\n")
        }.joined(separator: "\n")

        return [
            parsed(
                """
                @Functor
                \(access)enum Base<\(recursive)> {
                    \(declarations)

                }
                """
            )
        ]
    }

    private static func parsed(_ source: String) -> DeclSyntax { DeclSyntax(stringLiteral: source) }
}

private final class Qualification: SyntaxRewriter {
    let name: TokenSyntax

    init(_ name: TokenSyntax) {
        self.name = name.trimmed
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: MemberTypeSyntax) -> TypeSyntax {
        guard let base = node.baseType.as(IdentifierTypeSyntax.self), base.moduleSelector == nil,
            base.name.text == "Self"
        else { return super.visit(node) }
        return TypeSyntax(node.with(\.baseType, TypeSyntax(base.with(\.name, name))))
    }
}
