import SwiftSyntax
import SwiftSyntaxBuilder
import Type_Algebra_Syntax

enum Derivation {}

extension Derivation {
    static func expansion(of declaration: some DeclGroupSyntax) -> [DeclSyntax] {
        do throws(Type.Failure) {
            return try members(of: declaration)
        } catch { return [DeclSyntax(stringLiteral: "#error(\(String(reflecting: "@Functor " + String(describing: error))))")] }
    }

    // WHY: Type Algebra Syntax throws untyped; it throws only Type.Failure.
    private static func members(of declaration: some DeclGroupSyntax) throws(Type.Failure) -> [DeclSyntax] {
        do {
            return try Type.Syntax.Mapping.members(
                of: declaration,
                method: "map",
                parameters: [.init("Mapped", forward: "transform")]
            )
        } catch {
            throw (error as? Type.Failure) ?? Type.Failure(String(describing: error))
        }
    }
}
