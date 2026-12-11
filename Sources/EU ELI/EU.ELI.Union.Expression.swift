extension EU.ELI.Union {

    @frozen public enum Expression: Sendable, Hashable, CaseIterable {

        case work

        case language

        case languageAndFormat
    }
}
