extension EU.ELI {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case missing(Component.Name)

        case unexpected(Component.Name)

        case invalid(Component.Name, String)

        case base(String)

        case segmentCount(Int)

        case literal(expected: String, found: String)

        case template(String)

        case notEU(String)
    }
}
