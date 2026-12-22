import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

@testable import Functor_Macro_Plugin
@testable import Representable_Macro_Plugin

private func declaration<Node: DeclSyntaxProtocol>(_ source: String, as type: Node.Type) throws -> Node {
    try #require(Parser.parse(source: source).statements.first?.item.as(type))
}

@Test func `the refusal of a class names the declarations that are accepted`() throws {
    let source = try declaration("class C<A> {}", as: ClassDeclSyntax.self)
    do throws(MacroExpansionErrorMessage) {
        _ = try Functor_Macro_Plugin::Macro.expansion(
            of: "@Functor",
            providingMembersOf: source,
            conformingTo: [],
            in: BasicMacroExpansionContext()
        )
        Issue.record("a class was accepted")
    } catch {
        #expect(error.message.contains("struct or enum"))
    }
}

@Test(arguments: ["count", "values"])
func `a coordinate named like a derived member is refused`(name: String) throws {
    let source = try declaration("struct S { let \(name): Int; let other: Int }", as: StructDeclSyntax.self)
    #expect(throws: (any Swift.Error).self) { try Representable_Macro_Plugin::Derivation.members(of: source) }
}

@Test func `a struct that suppresses Copyable is refused`() throws {
    let source = try declaration("struct S: ~Copyable { let left: Int; let right: Int }", as: StructDeclSyntax.self)
    #expect(throws: (any Swift.Error).self) { try Representable_Macro_Plugin::Derivation.members(of: source) }
}
