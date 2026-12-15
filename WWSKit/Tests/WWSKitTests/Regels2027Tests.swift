import XCTest
@testable import WWSKit

/// Regels vanaf 1 januari 2027 (Besluit optimalisatie regelgeving voor de verhuur), volgens het
/// Beleidsboek Waarderingsstelsel zelfstandige woonruimte van de Huurcommissie, versie januari 2027.
final class Regels2027Tests: XCTestCase {
    let peil = Dag(2027, 2, 1)
    func regels() throws -> Regelset { try RegelsetBibliotheek.regelset(op: peil) }
    func bereken(_ w: WoningInvoer) throws -> Uitkomst { try Rekenmachine(regels: try regels()).bereken(w, peildatum: peil) }

    func testHuurtabel2027() throws {
        let t = try regels().maximaleHuurprijs
        XCTAssertEqual(t.tabel.count, 211)
        XCTAssertEqual(t.bedrag(bijPunten: 40), 257.45)
        XCTAssertEqual(t.bedrag(bijPunten: 12), 257.45)
        XCTAssertEqual(t.bedrag(bijPunten: 186), 1263.32)
        XCTAssertEqual(t.bedrag(bijPunten: 218), 1489.26)
        XCTAssertEqual(t.bedrag(bijPunten: 227), 1552.86)
        XCTAssertEqual(t.bedrag(bijPunten: 245), 1679.97)
        XCTAssertEqual(t.bedrag(bijPunten: 250), 1715.26)
        XCTAssertNotNil(t.twijfel?["96"])
    }

    func testGeenAftrekMeerZonderBuitenruimte() throws {
        XCTAssertEqual(try bereken(basisWoning()).rubriek("8")?.punten, 0)
        // In 2026 was dat nog 5 punten aftrek.
        XCTAssertEqual(try punten(basisWoning(), rubriek: "8"), -5)
    }

    func testLosBadEnLosseDoucheTellenApart() throws {
        func w(_ s: SanitaireRuimteInvoer) -> WoningInvoer { basisWoning { $0.sanitaireRuimten = [s] } }
        let apart = SanitaireRuimteInvoer(naam: "Badkamer", soort: .badkamer, douches: 1, baden: 1)
        XCTAssertEqual(try bereken(w(apart)).rubriek("6")?.punten, 10)
        XCTAssertEqual(try punten(w(apart), rubriek: "6"), 7) // 2026
        let combi = SanitaireRuimteInvoer(naam: "Badkamer", soort: .badkamer, badDouchecombinaties: 1)
        XCTAssertEqual(try bereken(w(combi)).rubriek("6")?.punten, 7)
    }

    func testWozMetKengetallenPeildatum2025() throws {
        // € 200.000 / 16.954 + (200.000 / 20) / 268 = 11,7966 + 37,3134 = 49,11 → 49,00
        XCTAssertEqual(try bereken(basisWoning()).rubriek("11")?.punten, 49)
    }

    func testKleinRijksmonumentRekentMet233() throws {
        let w = basisWoning { $0.monument = .rijksmonument; $0.contractStart = Dag(2027, 1, 1) }
        // 11,7966 + 10.000 / 233 = 11,7966 + 42,9185 = 54,7151 → 54,75
        XCTAssertEqual(try bereken(w).rubriek("11")?.punten, 54.75)
    }

    func testNogNietGepubliceerdeWaardenWordenNietGeschat() throws {
        // Zonder WOZ-waarde: de minimale WOZ-waarde voor 2027 is nog niet bekend.
        XCTAssertThrowsError(try bereken(basisWoning { $0.woz = WozInvoer() })) { fout in
            guard case WWSFout.nietEenduidig = fout else { return XCTFail("verwacht nietEenduidig, kreeg \(fout)") }
        }
        // WOZ-beschikking 2027 (waardepeildatum 1-1-2026): kengetallen nog niet bekend.
        XCTAssertThrowsError(try bereken(basisWoning { $0.woz = WozInvoer(waarde: 200_000, waardepeildatum: Dag(2026, 1, 1)) }))
        // Met een WOZ-waarde wordt gewaarschuwd dat het minimum nog niet bekend is.
        XCTAssertTrue(try bereken(basisWoning()).waarschuwingen.contains { $0.contains("minimale WOZ-waarde") })
    }

    /// Voorbeeld uit par. 2.13.8: 109 WOZ-punten + 109 overige = 218; met de cap 162, wordt 186;
    /// WOZ-prijsopslag € 1.489,26 − € 1.263,32 = € 225,94.
    func testWozPrijsopslagBijCap() throws {
        // 109 overige punten: 100 m² vertrek (100) + 4 verwarmde vertrekken... eenvoudiger: zoek een woning met 109 overig.
        var w = basisWoning()
        w.ruimten = [RuimteInvoer(naam: "Woonkamer", soort: .vertrek, functie: .woonkamer, oppervlakte: 66, verwarmd: true),
                     RuimteInvoer(naam: "Tuin", soort: .buitenruimte, oppervlakte: 10)]
        let zonderWoz = try bereken(w)
        let overig = zonderWoz.rubrieken.filter { $0.nummer != "11" }.map(\.punten).reduce(0, +)
        // Kies een WOZ-waarde die ruim boven de cap uitkomt.
        w.woz = WozInvoer(waarde: 865_000, waardepeildatum: Dag(2025, 1, 1))
        let u = try bereken(w)
        let begrensd = (overig * 0.33 / 0.67).rounded(.down)
        if overig + begrensd < 186.5 {
            XCTAssertEqual(u.totaal, 186)
            XCTAssertEqual(u.segment, .midden)
            let t = try regels().maximaleHuurprijs
            XCTAssertGreaterThan(u.wozPrijsopslag, 0)
            XCTAssertEqual(u.maximaleHuurZonderOpslag, 1263.32)
            XCTAssertEqual(u.maximaleHuur, Afronding.centen(1263.32 + u.wozPrijsopslag))
            XCTAssertTrue(u.prijsopslagStappen.contains { $0.contains("WOZ-prijsopslag") })
            _ = t
        } else {
            XCTFail("testwoning komt niet in het vangnet: overig \(overig)")
        }
    }

    func testBedragUitHetVoorbeeld() throws {
        let t = try regels().maximaleHuurprijs
        XCTAssertEqual(Afronding.centen(t.bedrag(bijPunten: 218)! - t.bedrag(bijPunten: 186)!), 225.94)
    }

    func testSegmentgrensSociaalIsNogNietGeverifieerd() throws {
        XCTAssertFalse(try regels().segmenten.geverifieerd)
        XCTAssertTrue(try bereken(basisWoning()).waarschuwingen.contains { $0.contains("segmentgrenzen") })
    }

    /// Par. 2.1.6: 255 punten = € 1.715,26 + 5 × € 7,06 = € 1.750,56.
    func testMeerDan250Punten() throws {
        XCTAssertEqual(try regels().maximaleHuurprijs.bedrag(bijPunten: 255), 1750.56)
        // 2026: de bron in de app geeft geen formule.
        XCTAssertNil(try regels2026().maximaleHuurprijs.bedrag(bijPunten: 255))
    }

    // MARK: Kamers (onzelfstandig) 2027

    func testKamertabel2027() throws {
        let r = try KamerRegels.laad(op: peil)
        XCTAssertEqual(r.regelsetJaar, 2027)
        let t = r.maximaleHuurprijs
        XCTAssertEqual(t.tabel.count, 250)
        XCTAssertEqual(t.bedrag(bijPunten: 1), 10.63)
        XCTAssertEqual(t.bedrag(bijPunten: 100), 845.96)
        XCTAssertEqual(t.bedrag(bijPunten: 206), 1421.14)
        XCTAssertEqual(t.bedrag(bijPunten: 216), 1475.46)
        XCTAssertEqual(t.bedrag(bijPunten: 240), 1605.68)
        XCTAssertEqual(t.bedrag(bijPunten: 250), 1659.95)
        XCTAssertEqual(t.bedrag(bijPunten: 252), 1670.81)
        XCTAssertEqual(try KamerRegels.laad(op: Dag(2026, 12, 31)).regelsetJaar, 2026)
        XCTAssertEqual(r.corop.perPeildatum.keys.sorted(), ["2025-01-01"])
    }

    func testKamerAftrekToegangViaPrivevertrek() throws {
        let r = try KamerRegels.laad(op: peil)
        var k = KamerInvoer()
        k.priveVertrekken = 14; k.verwarmdePriveVertrekken = 1; k.bouwjaar = 2005
        func aftrek(_ k: KamerInvoer) throws -> Double? {
            try Kamerberekening.bereken(k, regels: r, peildatum: peil).rubrieken.first { $0.nummer == "13" }?.punten
        }
        XCTAssertEqual(try aftrek(k), 0)
        k.viaPriveVertrekAnder = true
        XCTAssertEqual(try aftrek(k), -4)
        k.anderViaEigenPriveVertrek = true
        XCTAssertEqual(try aftrek(k), -8)
        // De oude regel (via een vertrek van de verhuurder) telt in 2027 niet meer apart.
        k.alleenViaVertrekVerhuurder = true
        XCTAssertEqual(try aftrek(k), -8)
        // Los bad en losse douche: 3 + 5 = 8 punten.
        var b = KamerInvoer(); b.sanitair = [KamerSanitair(douches: 1, baden: 1, kamers: 1)]
        XCTAssertEqual(try Kamerberekening.bereken(b, regels: r, peildatum: peil).rubrieken.first { $0.nummer == "6" }?.punten, 8)
    }
}
