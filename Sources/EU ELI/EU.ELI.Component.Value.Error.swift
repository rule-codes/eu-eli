extension EU.ELI.Component.Value {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case invalid(String)
    }
}
