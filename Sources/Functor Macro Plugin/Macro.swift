import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxMacros

public struct Macro: MemberMacro {}

extension Macro {
    public static func expansion(
        of _: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo _: [TypeSyntax],
        in _: some MacroExpansionContext
    ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        if let enumeration = declaration.as(EnumDeclSyntax.self) {
            return Derivation.expansion(of: enumeration)
        }
        guard let declaration = declaration.as(StructDeclSyntax.self) else {
            throw Algebra.Shape.Failure(
                "@Functor applies to a generic struct or enum declaration only."
            )
        }
        return Derivation.expansion(of: declaration)
    }
}
