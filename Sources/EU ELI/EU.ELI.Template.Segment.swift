extension EU.ELI.Template {

    @frozen public enum Segment: Sendable, Hashable {

        case literal(String)

        case component(EU.ELI.Component.Name)

        case subdivisions
    }
}
