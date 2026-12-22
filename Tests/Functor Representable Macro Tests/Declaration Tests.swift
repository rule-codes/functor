#if Finite
    import Functor
    import Functor_Representable_Macro
    import Testing

    @Representable private struct Twin {
        let left: Int
        let right: Int
    }

    @Representable private struct `default`<A> {
        let `default`: A
        let other: A
    }

    struct Hidden {
        let value: Int
    }

    @Representable public struct Holder {
        let first: Hidden
        let second: Hidden
    }

    @Test func `a private struct, a name in backticks and a field of an internal type derive`() {
        #expect(Twin.tabulate { $0 == .left ? 1 : 2 }.index(.right) == 2)
        #expect(`default`<Int>.tabulate { $0 == .default ? 1 : 2 }.index(.default) == 1)
        #expect(Holder.tabulate { _ in Hidden(value: 3) }.index(.first).value == 3)
    }
#endif
