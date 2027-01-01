#if Finite
    import Cardinal
    import Functor
    import Functor_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Test(.hang) func `derived AP is cross the public boundary`() async throws {
        let value = Functor.Coordinates<Int>.tabulate { $0 == .x ? 2 : 3 }
        let coordinate: Functor.Coordinates<String>.Index = Functor.Coordinates<Int>.Index.x
        #expect(value.map(String.init).index(coordinate) == "2")
        #expect(Functor.CoordinatesIndex.count.rawValue == 2)
        #expect(value.traverseOptional { $0 > 0 ? String($0) : nil }?.index(.y) == "3")
        let sequential = await value.traverseSequential { String($0) }
        #expect(sequential.index(.x) == "2")
    }
#endif
