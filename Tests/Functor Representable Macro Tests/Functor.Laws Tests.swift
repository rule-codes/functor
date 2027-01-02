#if Finite
    import Functor
    import Functor_Representable_Macro
    import Functor_Test_Support
    import Testing

    @Representable private struct Triple<A> {
        let first: A
        let second: A
        let third: A
    }

    extension Triple: Functor.Representable {}

    private enum Side: CaseIterable {
        case left
        case right
    }

    private struct Constant: Functor.Representable {
        let first: Int
        let second: Int

        func index(_ coordinate: Side) -> Int { coordinate == .left ? first : second }

        static func tabulate(_ value: (Side) -> Int) -> Self {
            Self(first: value(.left), second: value(.left))
        }
    }

    @Suite
    struct `Functor.Laws Tests` {
        @Test
        func `a derived representation satisfies both laws`() {
            #expect(Functor.Laws.representation(Triple(first: 2, second: 3, third: 5)))
            #expect(Functor.Laws.tabulation({ String(describing: $0) }, into: Triple<String>.self))
        }

        @Test
        func `a table that forgets a coordinate breaks both laws`() {
            #expect(!Functor.Laws.representation(Constant(first: 1, second: 2)))
            #expect(!Functor.Laws.tabulation({ $0 == .left ? 0 : 1 }, into: Constant.self))
        }
    }
#endif
