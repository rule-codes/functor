import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {}

extension Derivation {
    static func base(of declaration: EnumDeclSyntax) -> [DeclSyntax] {
        do throws(Algebra.Shape.Failure) { try validate(declaration) } catch {
            return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: String(describing: error))))")]
        }
        let access = Algebra.Shape.Syntax.Recursion.access(of: declaration)
        let cases = Algebra.Shape.Syntax.Recursion.elements(of: declaration)
        let recursive = Algebra.Shape.Syntax.Member.unused("Recursive", in: declaration)
        let declarations = cases.map { element in
            let parameters = Algebra.Shape.Syntax.Recursion.parameters(of: element).map { parameter in
                let type =
                    Algebra.Shape.Syntax.Recursion.isRecursive(parameter.type, in: declaration)
                    ? recursive
                    : parameter.type.trimmedDescription
                guard let label = Algebra.Shape.Syntax.Recursion.label(of: parameter) else { return type }
                return "\(label): \(type)"
            }.joined(separator: ", ")
            return parameters.isEmpty
                ? "case \(element.name.text)"
                : "case \(element.name.text)(\(parameters))"
        }.joined(separator: "\n")

        return [
            """
            @Functor
            \(raw: access)enum Base<\(raw: recursive)> {
                \(raw: declarations)

            }
            """
        ]
    }

    private static func validate(_ declaration: EnumDeclSyntax) throws(Algebra.Shape.Failure) {
        try Algebra.Shape.Syntax.Recursion.validate(declaration)
    }
}
