#if Finite
    import Functor
    import Functor_Representable_Macro
    import Standard_Library_Extensions_Test_Support
    import Testing
    import Traversable_Macro

    @Traversable struct Wrapped<A> {
        let value: A
    }

    @Representable struct Pair {
        let left: Int
        let right: Int
    }

    @Test(.hang) func `traversal and representation derive under main-actor default isolation`() async {
        let doubled = await Wrapped(value: 2).traverseSequential { $0 * 2 }
        #expect(doubled.value == 4)
        #expect(Pair.tabulate { $0 == .left ? 1 : 2 }.index(.right) == 2)
    }
#endif
