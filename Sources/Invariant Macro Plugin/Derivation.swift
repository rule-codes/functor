import SwiftSyntax
import Type_Algebra_Syntax

enum Derivation {}

extension Derivation {
    static func members(of declaration: some DeclGroupSyntax) throws(Type.Failure) -> [DeclSyntax] {
        guard let structure = declaration.as(StructDeclSyntax.self) else { throw Type.Failure("@Invariant requires a struct") }
        // WHY: Type Algebra Syntax throws untyped; it throws only Type.Failure.
        do {
            return try Type.Syntax.Mapping.members(
                of: structure,
                method: "imap",
                parameters: [.init("Mapped", forward: "forward", backward: "backward")]
            )
        } catch {
            throw (error as? Type.Failure) ?? Type.Failure(String(describing: error))
        }
    }
}
