import SwiftParser
import SwiftSyntax
import Testing

@testable import Representable_Macro_Plugin

private func structure(_ source: String) throws -> StructDeclSyntax {
    try #require(Parser.parse(source: source).statements.first?.item.as(StructDeclSyntax.self))
}

@Suite struct `Derivation Tests` {
    @Test(arguments: ["count", "values"])
    func `a coordinate named like a derived member is refused`(name: String) throws {
        let source = try structure("struct S { let \(name): Int; let other: Int }")
        #expect(throws: (any Swift.Error).self) { try Representable_Macro_Plugin::Derivation.members(of: source) }
    }

    @Test func `a struct that suppresses Copyable is refused`() throws {
        let source = try structure("struct S: ~Copyable { let left: Int; let right: Int }")
        #expect(throws: (any Swift.Error).self) { try Representable_Macro_Plugin::Derivation.members(of: source) }
    }
}
