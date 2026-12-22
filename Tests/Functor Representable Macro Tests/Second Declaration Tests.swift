#if Finite
    import Functor
    import Functor_Representable_Macro
    import Testing

    @Representable private struct Twin {
        let near: Int
        let far: Int
    }

    @Test func `two private structs of one name in two files do not clash`() {
        #expect(Twin.tabulate { $0 == .near ? 1 : 2 }.index(.far) == 2)
    }
#endif
