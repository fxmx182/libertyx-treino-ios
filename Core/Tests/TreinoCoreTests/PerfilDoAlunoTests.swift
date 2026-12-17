import XCTest
@testable import TreinoCore

/// PerfilDoAluno: IMC e o JSON só com o que foi preenchido.
final class PerfilDoAlunoTests: XCTestCase {
    func testIMCEntrePesoEAltura() throws {
        let perfil = PerfilDoAluno(pesoKg: 70, alturaCm: 175)
        let imc = try XCTUnwrap(perfil.imc)
        XCTAssertEqual(imc, 70 / (1.75 * 1.75), accuracy: 0.001)
        XCTAssertEqual(perfil.imcArredondado, 23)
    }

    func testIMCFaltaPesoOuAltura() {
        XCTAssertNil(PerfilDoAluno(pesoKg: 70).imc)
        XCTAssertNil(PerfilDoAluno(alturaCm: 175).imc)
        XCTAssertNil(PerfilDoAluno().imc)
        XCTAssertNil(PerfilDoAluno(pesoKg: 0, alturaCm: 175).imc, "zero nao divide")
        XCTAssertNil(PerfilDoAluno(pesoKg: 70, alturaCm: -175).imc)
        XCTAssertNil(PerfilDoAluno().imcArredondado)
    }

    func testTudoEPorcional() {
        let perfil = PerfilDoAluno()
        XCTAssertNil(perfil.nome)
        XCTAssertNil(perfil.idade)
        XCTAssertNil(perfil.sexo)
        XCTAssertNil(perfil.nivel)
        XCTAssertNil(perfil.diasPorSemana)
        XCTAssertNil(perfil.restricoes)
    }

    func testSoOQueExisteVaiParaOJSON() throws {
        let perfil = PerfilDoAluno(nome: "Ana", sexo: .feminino, pesoKg: 62,
                                   objetivo: .emagrecimento, nivel: .iniciante, diasPorSemana: 4)
        XCTAssertEqual(try chavesDoPerfil(perfil),
                       ["nome", "sexo", "pesoKg", "objetivo", "nivel", "diasPorSemana"])

        XCTAssertEqual(try chavesDoPerfil(PerfilDoAluno()), [])
    }

    func testValoresCrusSaoOsDoServidor() throws {
        let perfil = PerfilDoAluno(sexo: .masculino, objetivo: .hipertrofia, nivel: .avancado)
        let objeto = try objetoDoPerfil(perfil)
        XCTAssertEqual(objeto["sexo"] as? String, "masculino")
        XCTAssertEqual(objeto["objetivo"] as? String, "hipertrofia")
        XCTAssertEqual(objeto["nivel"] as? String, "avancado")
    }

    func testPerfilVoltaIgualDoJSON() throws {
        let perfil = PerfilDoAluno(nome: "Ana", idade: 34, sexo: .outro, pesoKg: 62.5, alturaCm: 165,
                                   objetivo: .forca, nivel: .intermediario, diasPorSemana: 5,
                                   restricoes: "joelho", alimentacao: "vegetariana")
        XCTAssertEqual(try PerfilDoAluno.decodificar(perfil.codificar()), perfil)
    }

    // MARK: - Ajuda

    private func chavesDoPerfil(_ perfil: PerfilDoAluno) throws -> Set<String> {
        return Set(try objetoDoPerfil(perfil).keys)
    }

    private func objetoDoPerfil(_ perfil: PerfilDoAluno) throws -> [String: Any] {
        return try JSONSerialization.jsonObject(with: JSONEncoder().encode(perfil)) as? [String: Any] ?? [:]
    }
}