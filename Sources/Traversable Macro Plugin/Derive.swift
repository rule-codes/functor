import Algebra_Shape_Macro_Support
import SwiftSyntax
import SwiftSyntaxMacros

struct Derive: MemberMacro {}

extension Derive {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        try Derivation.members(of: declaration)
    }
}
