public import SwiftSyntax
import Algebra_Shape_Macro_Support

public enum Derivation {}

extension Derivation {
    public static func members(of declaration: some DeclGroupSyntax) throws -> [DeclSyntax] {
        guard let structure = declaration.as(StructDeclSyntax.self) else { throw Algebra.Shape.Failure("@Invariant requires a struct") }
        return try Algebra.Shape.Syntax.Mapping.members(
            of: structure,
            method: "imap",
            parameters: [.init("Mapped", forward: "forward", backward: "backward")]
        )
    }
}
