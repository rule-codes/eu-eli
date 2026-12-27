import EU_ELI
import IETF_RFC_3986
import ISO_3166_1
import ISO_639
import ISO_8601_1
import Testing

enum `ELI Tests` {}

extension `ELI Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ELI Tests`.Test.Unit {

    @Test
    func `an EU act in the Official Journal is built from its components and parsed back`() throws {
        let gdpr = try EU.ELI(
            template: .eu(.officialJournal),
            components: EU.ELI.Components(
                date: ISO.`8601`.`1`.CalendarDate.Reduced(year: 2016),
                type: EU.ELI.Component.Value("reg"),
                naturalIdentifier: EU.ELI.Component.Value("679")
            )
        )
        #expect(gdpr.uri.value == "http://data.europa.eu/eli/reg/2016/679/oj")
        let parsed = try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/oj")
        #expect(parsed == gdpr)
        #expect(parsed.components.type?.text == "reg")
        #expect(parsed.components.year == 2016)
        #expect(parsed.components.naturalIdentifier?.text == "679")
    }

    @Test(arguments: [
        "http://data.europa.eu/eli/reg/2016/679/oj",
        "http://data.europa.eu/eli/reg/2016/679/oj/eng",
        "http://data.europa.eu/eli/dir/2000/31/oj/fra/pdf",
        "http://data.europa.eu/eli/dir/2000/31/art_1/par_2/oj",
        "http://data.europa.eu/eli/reg/2019/1241/art_2/oj",
        "http://data.europa.eu/eli/reg/2009/423/corrigendum/2009-05-26/oj",
        "http://data.europa.eu/eli/reg/2000/2814/corrigendum/2001-02-23/1/oj",
        "http://data.europa.eu/eli/reg/2010/185/2013-07-11",
        "http://data.europa.eu/eli/reg/2016/679/2016-05-04/eng/html",
        "http://data.europa.eu/eli/dec_impl/2016/2122/2016-12-09",
        "http://data.europa.eu/eli/dec/2014/445(1)/oj",
        "http://data.europa.eu/eli/treaty/tfeu_2016/art_246/oj",
        "http://data.europa.eu/eli/treaty/acc_2005/pro_1/art_15/sign",
        "http://data.europa.eu/eli/dec/2009/496",
        "http://data.europa.eu/eli/dec/2009/496/fra",
        "http://data.europa.eu/eli/C/2024/5444",
        "http://data.europa.eu/eli/C/2023/236/corrigendum/2023-11-06/oj",
        "http://data.europa.eu/eli/treaty/acc_2003/corrigendum/2004-04-28/4/oj",
        "http://data.europa.eu/eli/treaty/acc_2012/corrigendum/2016-06-07/oj",
        "http://data.europa.eu/eli/treaty/withd_2020/2020-06-13",
    ])
    func `the EU's own ELIs print as they were read`(text: String) throws {
        #expect(try EU.ELI(eu: text).description == text)
    }

    @Test
    func `each EU ELI matches the EUR-Lex template it was written to`() throws {
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/oj").template == .eu(.officialJournal))
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/oj/eng").template == .eu(.officialJournal, .language))
        #expect(
            try EU.ELI(eu: "http://data.europa.eu/eli/dir/2000/31/oj/fra/pdf").template
                == .eu(.officialJournal, .languageAndFormat)
        )
        #expect(
            try EU.ELI(eu: "http://data.europa.eu/eli/reg/2009/423/corrigendum/2009-05-26/oj").template
                == .eu(.corrigendum)
        )
        #expect(
            try EU.ELI(eu: "http://data.europa.eu/eli/reg/2000/2814/corrigendum/2001-02-23/1/oj").template
                == .eu(.corrigendumSequence)
        )
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/reg/2010/185/2013-07-11").template == .eu(.consolidated))
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/treaty/tfeu_2016/art_246/oj").template == .eu(.officialJournal, of: .treaty))
        #expect(
            try EU.ELI(eu: "http://data.europa.eu/eli/treaty/acc_2005/pro_1/art_15/sign").template == .eu(.signature, of: .treaty)
        )
        #expect(
            try EU.ELI(eu: "http://data.europa.eu/eli/treaty/acc_2003/corrigendum/2004-04-28/4/oj").template
                == .eu(.corrigendumSequence, of: .treaty)
        )
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/treaty/withd_2020/2020-06-13").template == .eu(.consolidated, of: .treaty))
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/dec/2009/496").template == .eu(.abstract))
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/dec/2009/496/art_1").template == .eu(.abstract))
        #expect(try EU.ELI(eu: "http://data.europa.eu/eli/dec/2009/496/fra").template == .eu(.abstract, .language))
    }

    @Test
    func `the components carry their typed values`() throws {
        let consolidated = try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/2016-05-04/eng/html")
        #expect(consolidated.components.pointInTime == (try ISO.`8601`.`1`.CalendarDate(year: 2016, month: 5, day: 4)))
        #expect(consolidated.components.language?.iso639.alpha3 == .eng)
        #expect(consolidated.components.format?.text == "html")
        let corrigendum = try EU.ELI(eu: "http://data.europa.eu/eli/reg/2000/2814/corrigendum/2001-02-23/1/oj")
        #expect(corrigendum.components.publicationDate == (try ISO.`8601`.`1`.CalendarDate(year: 2001, month: 2, day: 23)))
        #expect(corrigendum.components.sequence?.text == "1")
        let article = try EU.ELI(eu: "http://data.europa.eu/eli/dir/2000/31/art_1/par_2/oj")
        #expect(article.components.subdivisions.map(\.text) == ["art_1", "par_2"])
        let treaty = try EU.ELI(eu: "http://data.europa.eu/eli/treaty/tfeu_2016/art_246/oj")
        #expect(treaty.components.naturalIdentifier?.text == "tfeu_2016")
        #expect(treaty.components.type == nil)
    }

    @Test
    func `a template is the RFC 6570 template the conclusions describe`() {
        #expect(
            EU.ELI.Template.eu(.officialJournal).description
                == "http://data.europa.eu/eli/{+type}/{+year}/{+natural_identifier}{/subdivision*}/oj"
        )
        #expect(
            EU.ELI.Template.eu(.consolidated, .language).description
                == "http://data.europa.eu/eli/{+type}/{+year}/{+natural_identifier}{/subdivision*}/{+point_in_time}/{+language}"
        )
    }

    @Test
    func `a national template reads and prints its own components`() throws {
        let template = try EU.ELI.Template(
            base: IETF.RFC.`3986`.URI("http://legilux.public.lu/eli"),
            segments: [
                .component(.agent), .component(.subagent), .component(.type), .component(.year), .component(.month),
                .component(.day), .component(.naturalIdentifier), .component(.version),
            ]
        )
        let law = try EU.ELI(IETF.RFC.`3986`.URI("http://legilux.public.lu/eli/etat/leg/loi/2016/12/23/a1/jo"), template: template)
        #expect(law.components.type?.text == "loi")
        #expect(law.components.year == 2016)
        #expect(law.components.month == 12)
        #expect(law.components.day == 23)
        #expect(law.components.naturalIdentifier?.text == "a1")
        #expect(law.components.version?.text == "jo")
        #expect(law.description == "http://legilux.public.lu/eli/etat/leg/loi/2016/12/23/a1/jo")
    }

    @Test
    func `a jurisdiction is an ISO 3166 code or an organisation's name, and a point in time is YYYYMMDD by default`() throws {
        let template = try EU.ELI.Template(
            base: IETF.RFC.`3986`.URI("https://example.org/eli"),
            segments: [.component(.jurisdiction), .component(.type), .component(.naturalIdentifier), .component(.pointInTime), .component(.language)]
        )
        let act = try EU.ELI(IETF.RFC.`3986`.URI("https://example.org/eli/LU/loi/a1/20170101/en"), template: template)
        #expect(act.components.jurisdiction == .country(.lu, code: "LU"))
        #expect(act.components.pointInTime == (try ISO.`8601`.`1`.CalendarDate(year: 2017, month: 1, day: 1)))
        #expect(act.components.language?.iso639.alpha2 == .en)
        #expect(act.description == "https://example.org/eli/LU/loi/a1/20170101/en")
        #expect(try EU.ELI.Jurisdiction("WTO") == .organisation("WTO"))
    }

    @Test
    func `a component value, a jurisdiction and a language print as they are written in the URI`() throws {
        #expect("\(try EU.ELI.Component.Value("445(1)"))" == "445(1)")
        #expect("\(try EU.ELI.Jurisdiction("LU")) \(try EU.ELI.Jurisdiction("WTO"))" == "LU WTO")
        #expect("\(try EU.ELI.Language("eng"))" == "eng")
    }
}

extension `ELI Tests`.Test.`Edge Case` {

    @Test
    func `components must match the template exactly`() {
        #expect(throws: EU.ELI.Error.missing(.naturalIdentifier)) {
            try EU.ELI(
                template: .eu(.officialJournal),
                components: EU.ELI.Components(date: ISO.`8601`.`1`.CalendarDate.Reduced(year: 2016), type: EU.ELI.Component.Value("reg"))
            )
        }
        #expect(throws: EU.ELI.Error.unexpected(.subdivision)) {
            try EU.ELI(
                template: EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org/eli"), segments: [.component(.type)]),
                components: EU.ELI.Components(type: EU.ELI.Component.Value("reg"), subdivisions: [EU.ELI.Component.Value("art_1")])
            )
        }
        #expect(throws: EU.ELI.Error.unexpected(.language)) {
            try EU.ELI(
                template: .eu(.officialJournal),
                components: EU.ELI.Components(
                    date: ISO.`8601`.`1`.CalendarDate.Reduced(year: 2016),
                    type: EU.ELI.Component.Value("reg"),
                    naturalIdentifier: EU.ELI.Component.Value("679"),
                    language: EU.ELI.Language("eng")
                )
            )
        }
    }

    @Test
    func `a component value is unreserved characters, with parentheses only in the natural identifier`() throws {
        #expect(throws: EU.ELI.Component.Value.Error.invalid("re/g")) { try EU.ELI.Component.Value("re/g") }
        #expect(throws: EU.ELI.Component.Value.Error.invalid("")) { try EU.ELI.Component.Value("") }
        #expect(throws: EU.ELI.Component.Value.Error.invalid("6 79")) { try EU.ELI.Component.Value("6 79") }
        #expect(throws: EU.ELI.Error.invalid(.type, "re(g)")) { try EU.ELI.Components(type: EU.ELI.Component.Value("re(g)")) }
        #expect(throws: EU.ELI.Error.invalid(.subdivision, "art(1)")) {
            try EU.ELI.Components(subdivisions: [EU.ELI.Component.Value("art(1)")])
        }
        #expect(throws: EU.ELI.Error.invalid(.sequence, "0")) { try EU.ELI.Components(sequence: EU.ELI.Component.Value("0")) }
        #expect(try EU.ELI.Components(naturalIdentifier: EU.ELI.Component.Value("445(1)")).naturalIdentifier?.text == "445(1)")
    }

    @Test
    func `year, month and day are one date, which the calendar must have`() throws {
        let template = try EU.ELI.Template(
            base: IETF.RFC.`3986`.URI("http://legilux.public.lu/eli"),
            segments: [.component(.type), .component(.year), .component(.month), .component(.day), .component(.naturalIdentifier)]
        )
        #expect(throws: EU.ELI.Error.invalid(.month, "13")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://legilux.public.lu/eli/loi/2016/13/23/a1"), template: template)
        }
        #expect(throws: EU.ELI.Error.invalid(.month, "00")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://legilux.public.lu/eli/loi/2016/00/23/a1"), template: template)
        }
        #expect(throws: EU.ELI.Error.invalid(.day, "30")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://legilux.public.lu/eli/loi/2016/02/30/a1"), template: template)
        }
        #expect(throws: EU.ELI.Error.invalid(.day, "7")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://legilux.public.lu/eli/loi/2016/10/7/a1"), template: template)
        }
        #expect(throws: EU.ELI.Error.missing(.month)) {
            try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://legilux.public.lu/eli"), segments: [.component(.year), .component(.day)])
        }
        #expect(throws: EU.ELI.Error.unexpected(.month)) {
            try EU.ELI(
                template: .eu(.abstract),
                components: EU.ELI.Components(
                    date: ISO.`8601`.`1`.CalendarDate.Reduced(year: 2016, month: 5),
                    type: EU.ELI.Component.Value("reg"),
                    naturalIdentifier: EU.ELI.Component.Value("679")
                )
            )
        }
    }

    @Test
    func `a URI that fits none of the EU's templates is refused`() {
        #expect(throws: EU.ELI.Error.notEU("http://data.europa.eu/eli/reg/16/679/oj")) {
            try EU.ELI(eu: "http://data.europa.eu/eli/reg/16/679/oj")
        }
        #expect(throws: EU.ELI.Error.notEU("http://data.europa.eu/eli/reg/2016/679/2016-02-30")) {
            try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/2016-02-30")
        }
        #expect(throws: EU.ELI.Error.notEU("https://eur-lex.europa.eu/eli/reg/2016/679/oj")) {
            try EU.ELI(eu: "https://eur-lex.europa.eu/eli/reg/2016/679/oj")
        }
        #expect(throws: EU.ELI.Error.notEU("http://data.europa.eu/eli/reg")) { try EU.ELI(eu: "http://data.europa.eu/eli/reg") }
        #expect(throws: EU.ELI.Error.notEU("http://data.europa.eu/eli/reg/2016/679/article6/oj")) {
            try EU.ELI(eu: "http://data.europa.eu/eli/reg/2016/679/article6/oj")
        }
        #expect(throws: EU.ELI.Error.notEU("http://data.europa.eu/eli/REG/2016/679/oj")) {
            try EU.ELI(eu: "http://data.europa.eu/eli/REG/2016/679/oj")
        }
    }

    @Test
    func `parsing against a template refuses another base, a wrong literal and a wrong count`() throws {
        let template = EU.ELI.Template.eu(.officialJournal)
        #expect(throws: EU.ELI.Error.base("http://example.org/eli/reg/2016/679/oj")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://example.org/eli/reg/2016/679/oj"), template: template)
        }
        #expect(throws: EU.ELI.Error.literal(expected: "oj", found: "eng")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/2016/679/eng"), template: template)
        }
        #expect(throws: EU.ELI.Error.segmentCount(3)) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/2016/oj"), template: template)
        }
        #expect(throws: EU.ELI.Error.invalid(.language, "xyz")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/2016/679/oj/xyz"), template: .eu(.officialJournal, .language))
        }
    }

    @Test
    func `a template's base may be a host without a path`() throws {
        let template = try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org"), segments: [.component(.type)])
        let act = try EU.ELI(IETF.RFC.`3986`.URI("http://example.org/reg"), template: template)
        #expect(act.components.type?.text == "reg")
        #expect(act.description == "http://example.org/reg")
        #expect(throws: EU.ELI.Error.segmentCount(0)) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://example.org"), template: template)
        }
    }

    @Test
    func `a template base is an absolute URI without a trailing slash, and names each component once`() throws {
        #expect(throws: EU.ELI.Error.base("http://example.org/eli/")) {
            try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org/eli/"), segments: [])
        }
        #expect(throws: EU.ELI.Error.template("year")) {
            try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org/eli"), segments: [.component(.year), .component(.year)])
        }
    }

    @Test
    func `each EU template names its work, version and expression`() throws {
        #expect(
            EU.ELI.Template.eu(.consolidated, .languageAndFormat, of: .treaty).description
                == "http://data.europa.eu/eli/treaty/{+natural_identifier}{/subdivision*}/{+point_in_time}/{+language}/{+format}"
        )
        #expect(
            EU.ELI.Template.eu(.signature, .work, of: .act).description
                == "http://data.europa.eu/eli/{+type}/{+year}/{+natural_identifier}{/subdivision*}/sign"
        )
        var templates: Set<EU.ELI.Template> = []
        for work in EU.ELI.Union.Work.allCases {
            for version in EU.ELI.Union.Version.allCases {
                for expression in EU.ELI.Union.Expression.allCases {
                    templates.insert(.eu(version, expression, of: work))
                }
            }
        }
        #expect(templates.count == 36)
    }
}

extension `ELI Tests`.Test.`Edge Case` {
    @Test(arguments: ["https:///eli", "https://example.org:65536/eli"])
    func `a base needs a host and a port that Port can hold`(text: String) throws {
        let base = try IETF.RFC.`3986`.URI(text)
        #expect(throws: EU.ELI.Error.base(text)) {
            try EU.ELI.Template(base: base, segments: [])
        }
    }
}

extension `ELI Tests`.Test.Unit {

    @Test
    func `a template that names every component reads and prints each in its place`() throws {
        let template = try EU.ELI.Template(
            base: IETF.RFC.`3986`.URI("https://example.org/eli"),
            segments: [
                .component(.jurisdiction), .component(.agent), .component(.subagent), .component(.year), .component(.month),
                .component(.day), .component(.type), .component(.subtype), .component(.domain), .component(.naturalIdentifier),
                .subdivisions, .component(.pointInTime), .component(.version), .component(.language), .component(.format),
                .component(.publicationDate), .component(.sequence),
            ]
        )
        #expect(
            template.description
                == "https://example.org/eli/{+jurisdiction}/{+agent}/{+sub_agent}/{+year}/{+month}/{+day}/{+type}/{+sub_type}/{+domain}/{+natural_identifier}{/subdivision*}/{+point_in_time}/{+version}/{+language}/{+format}/{+publication_date}/{+sequence}"
        )
        let text = "https://example.org/eli/LU/etat/leg/0987/02/03/loi/org/tax/a(1)/art_1/par_2/20170101/v1/fr/html/20180203/4"
        let act = try EU.ELI(IETF.RFC.`3986`.URI(text), template: template)
        #expect(act.description == text)
        #expect(act.components.subtype?.text == "org")
        #expect(act.components.domain?.text == "tax")
        #expect(act.components.subdivisions.map(\.text) == ["art_1", "par_2"])
        #expect(act.components.date == (try ISO.`8601`.`1`.CalendarDate.Reduced(year: 987, month: 2, day: 3)))
    }

    @Test
    func `the literals on both sides of the subdivisions are compared`() throws {
        let template = EU.ELI.Template.eu(.officialJournal, of: .treaty)
        #expect(throws: EU.ELI.Error.literal(expected: "treaty", found: "reg")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/tfeu_2016/art_1/oj"), template: template)
        }
        #expect(throws: EU.ELI.Error.literal(expected: "oj", found: "art_2")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/treaty/tfeu_2016/art_1/art_2"), template: template)
        }
    }
}

extension `ELI Tests`.Test.`Edge Case` {

    @Test
    func `the path of a base is compared segment by segment, empty segments included`() throws {
        for text in ["http://data.europa.eu/other/reg/2016/679/oj", "http://data.europa.eu//eli/reg/2016/679/oj", "http://data.europa.eu"] {
            #expect(throws: EU.ELI.Error.base(text)) {
                try EU.ELI(IETF.RFC.`3986`.URI(text), template: .eu(.officialJournal))
            }
        }
        let template = try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org/a//eli"), segments: [.component(.type)])
        #expect(try EU.ELI(IETF.RFC.`3986`.URI("http://example.org/a//eli/loi"), template: template).description == "http://example.org/a//eli/loi")
    }

    @Test
    func `an empty segment is no component value`() {
        #expect(throws: EU.ELI.Error.invalid(.naturalIdentifier, "")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/2016//oj"), template: .eu(.officialJournal))
        }
        #expect(throws: EU.ELI.Error.invalid(.subdivision, "")) {
            try EU.ELI(IETF.RFC.`3986`.URI("http://data.europa.eu/eli/reg/2016/679//oj"), template: .eu(.officialJournal))
        }
    }

    @Test(arguments: [
        ("16/12/23", EU.ELI.Error.invalid(.year, "16")),
        ("2016-12/12/23", .invalid(.year, "2016-12")),
        ("2016/1/23", .invalid(.month, "1")),
        ("2016/12-23/23", .invalid(.month, "12-23")),
        ("2016/12/00", .invalid(.day, "00")),
        ("2016/12/32", .invalid(.day, "32")),
        ("2015/02/29", .invalid(.day, "29")),
    ])
    func `a year has four digits, and a month and a day two`(path: String, error: EU.ELI.Error) throws {
        let template = try EU.ELI.Template(
            base: IETF.RFC.`3986`.URI("http://example.org"),
            segments: [.component(.year), .component(.month), .component(.day)]
        )
        #expect(throws: error) { try EU.ELI(IETF.RFC.`3986`.URI("http://example.org/" + path), template: template) }
    }

    @Test
    func `a jurisdiction is letters, and two letters that are no country are an organisation`() throws {
        #expect(throws: EU.ELI.Error.invalid(.jurisdiction, "L1")) { try EU.ELI.Jurisdiction("L1") }
        #expect(throws: EU.ELI.Error.invalid(.jurisdiction, "")) { try EU.ELI.Jurisdiction("") }
        #expect(try EU.ELI.Jurisdiction("XX") == .organisation("XX"))
    }

    @Test
    func `a template refuses a literal that is no token, subdivisions named twice and a base that is no URI`() throws {
        let base = try IETF.RFC.`3986`.URI("http://example.org")
        #expect(throws: EU.ELI.Error.template("a/b")) { try EU.ELI.Template(base: base, segments: [.literal("a/b")]) }
        #expect(throws: EU.ELI.Error.template("subdivision")) {
            try EU.ELI.Template(base: base, segments: [.subdivisions, .subdivisions])
        }
        #expect(throws: EU.ELI.Error.template("subdivision")) {
            try EU.ELI.Template(base: base, segments: [.component(.subdivision)])
        }
        #expect(throws: EU.ELI.Error.template("http://example.org/{/{+type}")) {
            try EU.ELI.Template(base: IETF.RFC.`3986`.URI(unchecked: "http://example.org/{"), segments: [.component(.type)])
        }
    }

    @Test
    func `a text that is no URI is no EU ELI`() {
        #expect(throws: EU.ELI.Error.notEU("a b")) { try EU.ELI(eu: "a b") }
    }
}

extension `ELI Tests`.Test.Unit {

    @Test
    func `a template with a year and a month reads a date without a day`() throws {
        let template = try EU.ELI.Template(base: IETF.RFC.`3986`.URI("http://example.org"), segments: [.component(.year), .component(.month)])
        let act = try EU.ELI(IETF.RFC.`3986`.URI("http://example.org/2016/12"), template: template)
        #expect(act.components.date == (try ISO.`8601`.`1`.CalendarDate.Reduced(year: 2016, month: 12)))
        #expect(act.description == "http://example.org/2016/12")
    }
}
