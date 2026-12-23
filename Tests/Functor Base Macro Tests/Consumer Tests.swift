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

enum Namespace {}

public enum Holder {}

extension Holder {
    @FunctorBase
    public indirect enum Chain {
        case end
        case link(Chain)
    }
}

@inlinable
public func exposed(_ layer: Holder.Chain.Base<Int>) -> Holder.Chain.Base<Int> { layer }

enum XML {
    struct Node {}
}

@FunctorBase
private indirect enum Node {
    enum Kind { case plain }

    case leaf(XML.Node)
    case tagged(Node.Kind, Self.Kind)
    case pair((Node), (Self))
}

@Test
func `a payload of another scope or a nested type is kept and a parenthesized one is mapped`() {
    guard case .tagged(.plain, .plain) = Node.Base<Int>.tagged(.plain, .plain).map({ $0 + 1 }),
        case .pair(2, 3) = Node.Base<Int>.pair(1, 2).map({ $0 + 1 }),
        case .leaf = Node.Base<Int>.leaf(XML.Node()).map({ $0 + 1 })
    else {
        Issue.record("a payload was taken for the wrong kind of position")
        return
    }
}
