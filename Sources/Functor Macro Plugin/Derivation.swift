import Algebra_Shape_Macro_Support
import SwiftSyntax
import SwiftSyntaxBuilder

enum Derivation {}

extension Derivation {
    static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(Algebra.Shape.Failure) {
            return try members(of: declaration)
        } catch { return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: "@Functor " + String(describing: error))))")] }
    }

    // WHY: Algebra Shape Macro Support throws untyped; it throws only Algebra.Shape.Failure.
    private static func members(of declaration: some DeclGroupSyntax) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        do {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: declaration,
                method: "map",
                parameters: [.init("Mapped", forward: "transform")]
            )
        } catch {
            throw (error as? Algebra.Shape.Failure) ?? Algebra.Shape.Failure(String(describing: error))
        }
    }
}
