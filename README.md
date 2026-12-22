# functor

Use this package when you need a structural mapping operation on your own type and would rather derive it than write it by hand.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/functor", branch: "main")`
- `.product(name: "Functor Representable Macro", package: "functor")`
- `.product(name: "Functor Traversable Macro", package: "functor")`
- `.product(name: "Functor Invariant Macro", package: "functor")`
- `.product(name: "Functor", package: "functor")`
- `.product(name: "Functor Base Macro", package: "functor")`

## Products

- `Functor Representable Macro` (library)
- `Functor Traversable Macro` (library)
- `Functor Invariant Macro` (library)
- `Functor` (library)
- `Functor Base Macro` (library)

## Traits

- `Finite`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Functor

- `Functor` (enum)
- `Functor()` (macro)
- `Functor.Traversal` (enum)

### Functor_Base_Macro

- `FunctorBase()` (macro)

### Functor_Base_Macro_Plugin

- `Macro` (struct)

### Functor_Macro_Plugin

- `Macro` (struct)

### Functor_Representable_Macro

- `Functor.Representable` (protocol)
- `Representable()` (macro)

### Functor_Test_Support

- `Functor.Coordinates` (struct)

### Invariant_Macro

- `Invariant()` (macro)

### Traversable_Macro

- `Traversable()` (macro)
