extension EU.ELI.Component.Value {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalid(String)
    }
}

extension EU.ELI.Component.Value.Error: Swift.Hashable {}
