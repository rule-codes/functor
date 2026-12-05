public import SwiftSyntax
import SwiftSyntaxBuilder
import Algebra_Shape_Macro_Support

public enum Derivation {}

extension Derivation {
    public static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: declaration,
                method: "map",
                parameters: [.init("Mapped", forward: "transform")]
            )
        } catch { return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: "@Functor " + String(describing: error))))")] }
    }
}
