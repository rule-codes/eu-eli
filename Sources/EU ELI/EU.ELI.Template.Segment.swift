extension EU.ELI.Template {

    @frozen public enum Segment: Hashable {

        case literal(String)

        case component(EU.ELI.Component.Name)

        case subdivisions
    }
}
