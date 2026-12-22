extension EU.ELI.Union {

    @frozen public enum Version: Hashable, CaseIterable {

        case corrigendumSequence

        case corrigendum

        case officialJournal

        case signature

        case consolidated

        case abstract
    }
}
