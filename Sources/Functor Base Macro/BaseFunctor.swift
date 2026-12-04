@attached(member, names: arbitrary)
public macro FunctorBase() =
    #externalMacro(
        module: "Functor_Base_Macro_Plugin",
        type: "Macro"
    )
