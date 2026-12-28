# ratio

Use this package when you need an exact conversion factor between two typed domains: you want to turn minutes into seconds, element counts into bytes, or bit indices into word locations without rounding and without mixing up which domain a quantity belongs to.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ratio", branch: "main")`
- `.product(name: "Ratio", package: "ratio")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Ratio` (library)

## Traits

- `Ordinal`
- `Difference`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Ratio

- `Ratio` (struct)
- `Ratio.Error` (enum)
