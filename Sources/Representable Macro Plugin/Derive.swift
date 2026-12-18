import Algebra_Shape_Syntax
import SwiftSyntax
import SwiftSyntaxMacros

struct Derive: MemberMacro, PeerMacro {}

extension Derive {
    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        try Derivation.members(of: declaration)
    }
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws(Algebra.Shape.Failure) -> [DeclSyntax] {
        try Derivation.index(of: declaration)
    }
}
