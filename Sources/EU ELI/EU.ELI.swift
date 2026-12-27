public import EU

extension EU {

    @frozen public struct ELI: Hashable {

        public let template: Template

        public let components: Components

        public init(template: Template, components: Components) throws(Error) {
            for name in Component.Name.allCases where name != .subdivision {
                let named = template.segments.contains(.component(name))
                let present = components.has(name)
                if named, !present {
                    throw .missing(name)
                }
                if !named, present {
                    throw .unexpected(name)
                }
            }
            if !template.hasSubdivisions, components.has(.subdivision) {
                throw .unexpected(.subdivision)
            }
            self.template = template
            self.components = components
        }
    }
}
