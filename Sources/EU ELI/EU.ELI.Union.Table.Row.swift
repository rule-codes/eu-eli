extension EU.ELI.Union.Table {

    internal struct Row {

        internal let work: EU.ELI.Template

        internal let language: EU.ELI.Template

        internal let languageAndFormat: EU.ELI.Template

        internal init(_ kind: EU.ELI.Union.Work, _ version: EU.ELI.Union.Version) {
            self.work = EU.ELI.Template(kind, version, .work)
            self.language = EU.ELI.Template(kind, version, .language)
            self.languageAndFormat = EU.ELI.Template(kind, version, .languageAndFormat)
        }
    }
}

extension EU.ELI.Union.Table.Row {

    internal subscript(expression: EU.ELI.Union.Expression) -> EU.ELI.Template {
        switch expression {
        case .work: work
        case .language: language
        case .languageAndFormat: languageAndFormat
        }
    }
}
