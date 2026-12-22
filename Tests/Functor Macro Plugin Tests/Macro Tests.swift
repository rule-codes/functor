import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacros
import Testing

@testable import Functor_Macro_Plugin

@Suite struct `Macro Tests` {
    @Test func `the refusal of a class names the declarations that are accepted`() throws {
        let source = try #require(Parser.parse(source: "class C<A> {}").statements.first?.item.as(ClassDeclSyntax.self))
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
}
