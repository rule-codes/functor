import Algebra_Shape_Macro_Support
import SwiftSyntax

enum Derivation {}

extension Derivation {
    static func members(of declaration: some DeclGroupSyntax) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        guard let structure = declaration.as(StructDeclSyntax.self) else { throw Algebra.Shape.Failure("@Invariant requires a struct") }
        do {
            return try Algebra.Shape.Syntax.Mapping.members(
                of: structure,
                method: "imap",
                parameters: [.init("Mapped", forward: "forward", backward: "backward")]
            )
        } catch {
            throw (error as? Algebra.Shape.Failure) ?? Algebra.Shape.Failure(String(describing: error))
        }
    }
}
