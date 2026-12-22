import Functor
import Testing
import Traversable_Macro

private final class Tally {
    var calls = 0
}

@Functor private struct State<A> {
    let run: () -> (A, A)
}

@Functor @Traversable private indirect enum Chain<A> {
    case empty
    case cons(A, Self)
}

@Functor private struct Paired<A> {
    typealias Both = (A, A)
    let both: Both
}

@Functor private struct Shadowing<Mapped> {
    let value: Mapped
}

private struct Error {}
private struct Result {}
private struct Optional {}

@Traversable private struct Homonyms<A> {
    let value: A
    let error: Functor_Tests.Error
    let result: Result
    let optional: Optional
}

private struct Failure: Swift.Error {}

@Traversable private enum Reply<A> {
    case ok(A)
    case bad(Failure)
}

@Functor @Traversable private struct Unwrapped<A> {
    let value: A
    let count: Int!
}

@Functor @Traversable private struct Keyword<A> {
    let `default`: A
}

@Traversable private struct Nothing<A> {
    let value: A
    let nothing: Void
}

extension Chain {
    var values: [A] {
        switch self {
        case .empty: []
        case .cons(let head, let tail): [head] + tail.values
        }
    }
}

@Suite struct `Declaration Tests` {
    @Test func `a mapped function that returns a pair calls the original once`() {
        let tally = Tally()
        let state = State<Int> {
            tally.calls += 1
            return (tally.calls, tally.calls)
        }
        let pair = state.map { $0 * 10 }.run()
        #expect(pair == (10, 10))
        #expect(tally.calls == 1)
    }

    @Test func `a recursive case is mapped and traversed all the way down`() async throws {
        let chain = Chain<Int>.cons(1, .cons(2, .empty))
        #expect(chain.map { $0 * 2 }.values == [2, 4])
        #expect(chain.traverseOptional { $0 }?.values == [1, 2])
        #expect(try chain.traverseResult { Swift.Result<Int, Failure>.success($0) }.get().values == [1, 2])
        #expect(await chain.traverseSequential { $0 + 1 }.values == [2, 3])
    }

    @Test func `an alias of the generic parameter is mapped`() {
        #expect(Paired<Int>(both: (1, 2)).map { $0 + 1 }.both == (2, 3))
    }

    @Test func `the declaration's own names are not hidden by the derived ones`() {
        #expect(Shadowing(value: 1).map { $0 + 1 }.value == 2)
        let homonyms = Homonyms(value: 1, error: Error(), result: Result(), optional: Optional())
        #expect(homonyms.traverseOptional { $0 }?.value == 1)
        guard case .ok(1) = Reply<Int>.ok(1).traverseOptional({ $0 }) else {
            Issue.record("a case that holds the user's Failure was not rebuilt")
            return
        }
    }

    @Test func `implicitly unwrapped, keyword and Void fields are carried`() {
        #expect(Unwrapped(value: 1, count: 3).map { $0 + 1 }.count == 3)
        #expect(Unwrapped(value: 1, count: nil).traverseOptional { $0 }?.count == nil)
        #expect(Keyword(default: 1).map { $0 + 1 }.default == 2)
        #expect(Keyword(default: 1).traverseOptional { $0 }?.default == 1)
        #expect(Nothing(value: 1, nothing: ()).traverseOptional { $0 }?.value == 1)
    }
}
