import Functor_Base_Macro
import SwiftParser
import SwiftSyntax
import Testing

@testable import Functor_Base_Macro_Plugin

@FunctorBase
private enum Upcoming {
    case current
    @available(macOS 99, iOS 99, tvOS 99, watchOS 99, visionOS 99, *)
    case future
}

@Test
func `the base layer of a case introduced later carries its availability`() throws {
    let source = "enum T { case current\n@available(macOS 99, *)\ncase future }"
    let declaration = try #require(Parser.parse(source: source).statements.first?.item.as(EnumDeclSyntax.self))
    let expansion = Derivation.base(of: declaration, in: []).map(\.description).joined()

    #expect(
        expansion == """
            @Functor
            enum Base<Recursive> {
                case current
            @available(macOS 99, *)
            case future

            }
            """
    )
}

@Test
func `a base layer with a case introduced later still maps the others`() {
    let layer = Upcoming.Base<Int>.current.map { $0 + 1 }

    guard case .current = layer else {
        Issue.record("Expected the current case")
        return
    }
}
