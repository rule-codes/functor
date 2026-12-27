import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {}

extension Derivation {
    static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(Algebra.Shape.Failure) {
            return try members(of: declaration)
        } catch { return [parsed("#error(\(String(reflecting: "@Functor " + String(describing: error))))")] }
    }

    private static func parsed(_ source: String) -> DeclSyntax { DeclSyntax(stringLiteral: source) }

    private static func members(of declaration: some DeclGroupSyntax) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        return try Algebra.Shape.Syntax.Mapping.members(
            of: declaration,
            method: "map",
            parameters: [.init("Mapped", forward: "transform")]
        )
    }
}
