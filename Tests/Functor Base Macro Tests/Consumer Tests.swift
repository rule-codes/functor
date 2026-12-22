import Functor_Base_Macro
import Testing

@FunctorBase
private indirect enum Natural {
    case zero
    case successor(Natural)
}

@Test
func `derived base functor maps recursive positions`() {
    let layer = Natural.Base<Int>.successor(21).map { $0 * 2 }

    guard case .successor(42) = layer else {
        Issue.record("Expected mapped successor")
        return
    }
}

struct Recursive {
    let value: Int
}

@FunctorBase
private indirect enum Named {
    case leaf(Recursive)
    case node(Named)
}

@Test
func `a payload type named Recursive is not taken for the recursion`() {
    let layer = Named.Base<Int>.leaf(Recursive(value: 5)).map { $0 + 1 }

    guard case .leaf(let payload) = layer, payload.value == 5 else {
        Issue.record("the payload was mapped as a recursive position")
        return
    }
}
