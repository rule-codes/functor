import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxMacros

public struct Macro: MemberMacro {}

extension Macro {
    public static func expansion(
        of _: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo _: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        guard let declaration = declaration.as(EnumDeclSyntax.self) else {
            throw Algebra.Shape.Failure(
                "@FunctorBase applies to an enum declaration only."
            )
        }
        return Derivation.base(of: declaration, in: context.lexicalContext)
    }
}
