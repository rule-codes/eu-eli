# eu-eli

Use this package when you build or read a European Legislation Identifier: an HTTP URI, such as http://data.europa.eu/eli/reg/2016/679/oj, that names an act from its components.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/eu-eli", branch: "main")`
- `.product(name: "EU ELI", package: "eu-eli")`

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
