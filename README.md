# eu-eli

An independent implementation of EU ELI. Not affiliated with, endorsed by or certified by the European Union.

Use this package when you build or read a European Legislation Identifier: an HTTP URI, such as http://data.europa.eu/eli/reg/2016/679/oj, that names an act from its components.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/eu-eli", branch: "main")`
- `.product(name: "EU ELI", package: "eu-eli")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `EU ELI` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### EU_ELI

- `EU.ELI` (struct)
- `EU.ELI.Component` (enum)
- `EU.ELI.Component.Name` (enum)
- `EU.ELI.Component.Value` (struct)
- `EU.ELI.Component.Value.Error` (enum)
- `EU.ELI.Components` (struct)
- `EU.ELI.Error` (enum)
- `EU.ELI.Jurisdiction` (enum)
- `EU.ELI.Language` (struct)
- `EU.ELI.Template` (struct)
- `EU.ELI.Template.Dates` (enum)
- `EU.ELI.Template.Segment` (enum)
- `EU.ELI.Union` (enum)
- `EU.ELI.Union.Expression` (enum)
- `EU.ELI.Union.Version` (enum)
- `EU.ELI.Union.Work` (enum)
