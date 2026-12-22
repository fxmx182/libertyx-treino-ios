import XCTest
@testable import TreinoCore

final class VisitaAcademiaTests: XCTestCase {
    /// 23/12/2026 10:00 UTC.
    private let dez = Date(timeIntervalSince1970: 1_798_020_000)

    /// Um registro com séries nos minutos dados, aberto em `aberto`.
    private func registro(_ exercicio: String, aberto: Double, series: [Double]) -> RegistroDeExercicio {
        let feitas = series.enumerated().map {
            SerieFeita(numero: $0.offset + 1, repeticoes: 10, peso: 40,
                       horario: dez.addingTimeInterval($0.element * 60))
        }
        return RegistroDeExercicio(exercicioID: exercicio, nomeDoExercicio: exercicio,
                                   data: dez.addingTimeInterval((series.last ?? aberto) * 60),
                                   series: feitas, duracao: ((series.last ?? aberto) - aberto) * 60)
    }

    private func historico(_ registros: [RegistroDeExercicio]) -> Historico {
        var historico = Historico()
        registros.forEach { historico.adicionar($0) }
        return historico
    }

    func testExerciciosSeguidosViramUmaVisita() {
        let visitas = historico([registro("supino", aberto: 0, series: [1, 3, 5]),
                                 registro("crucifixo", aberto: 7, series: [8, 10])]).visitas()
        XCTAssertEqual(visitas.count, 1)
        XCTAssertEqual(visitas[0].inicio, dez)
        XCTAssertEqual(visitas[0].fim, dez.addingTimeInterval(600))
        XCTAssertEqual(visitas[0].exercicios, 2)
        XCTAssertEqual(visitas[0].series, 5)
    }

    func testMaisDeUmaHoraParadoAbreOutraVisita() {
        let visitas = historico([registro("supino", aberto: 0, series: [1, 3]),
                                 registro("remada", aberto: 60, series: [63]),
                                 registro("corda", aberto: 123, series: [124])]).visitas()
        XCTAssertEqual(visitas.map(\.series), [3, 1])
        XCTAssertLessThan(visitas[0].fim, visitas[1].inicio)
    }

    func testExercicioAbertoHorasAntesNaoEsticaOTreino() {
        let visita = historico([registro("supino", aberto: 0, series: [300, 302])]).visitas()[0]
        XCTAssertEqual(visita.duracao, 7 * 60)
    }

    func testUmaSerieSoTemDuracaoMinima() {
        let visita = historico([registro("prancha", aberto: 0, series: [0])]).visitas()[0]
        XCTAssertEqual(visita.duracao, VisitaAcademia.duracaoMinima)
        XCTAssertEqual(visita.fim, dez)
    }

    func testRegistroSemSeriesNaoViraVisita() {
        XCTAssertTrue(historico([registro("supino", aberto: 0, series: [])]).visitas().isEmpty)
        XCTAssertTrue(Historico().visitas().isEmpty)
    }

    func testOIdNaoMudaQuandoAVisitaCresceNemAoReabrirOApp() throws {
        var historico = historico([registro("supino", aberto: 0, series: [1.005, 3.007])])
        let antes = historico.visitas()[0]
        historico.adicionar(registro("remada", aberto: 5, series: [6, 8]))
        let depois = try Historico.decodificar(historico.codificar()).visitas()[0]
        XCTAssertEqual(antes.id, depois.id)
        XCTAssertGreaterThan(depois.fim, antes.fim)
    }

    func testCaloriasAtivas() throws {
        let visita = VisitaAcademia(id: "a", inicio: dez, fim: dez.addingTimeInterval(3600),
                                    exercicios: 1, series: 1)
        XCTAssertEqual(try XCTUnwrap(visita.caloriasAtivas(pesoKg: 80)), 200, accuracy: 0.001)
        XCTAssertNil(visita.caloriasAtivas(pesoKg: nil))
        XCTAssertNil(visita.caloriasAtivas(pesoKg: 0))
    }

    // MARK: - O que falta enviar

    func testDesligadoNaoEnviaNada() {
        XCTAssertTrue(EnvioAoSaude().pendentes(historico([registro("supino", aberto: 0, series: [1])])).isEmpty)
    }

    func testLigarValeDeHojeEmDiante() {
        var envio = EnvioAoSaude()
        envio.ligar(em: dez.addingTimeInterval(1800))
        let ontem = registro("supino", aberto: -1440, series: [-1439])
        let hoje = registro("remada", aberto: 0, series: [1])
        XCTAssertEqual(envio.pendentes(historico([ontem, hoje])).map(\.series), [1])
        XCTAssertEqual(envio.pendentes(historico([ontem])), [])
    }

    func testVisitaEnviadaSoVoltaSeCrescer() throws {
        var envio = EnvioAoSaude()
        envio.ligar(em: dez)
        var historico = historico([registro("supino", aberto: 0, series: [1.005])])
        envio.marcarEnviada(try XCTUnwrap(envio.pendentes(historico).first))
        XCTAssertTrue(envio.pendentes(historico).isEmpty)

        // Fechar e abrir o app não reenvia (o arquivo guarda a hora sem os décimos).
        let reaberto = try Historico.decodificar(historico.codificar())
        let guardado = try JSONDecoder().decode(EnvioAoSaude.self, from: JSONEncoder().encode(envio))
        XCTAssertTrue(guardado.pendentes(reaberto).isEmpty)

        historico.adicionar(registro("remada", aberto: 3, series: [4]))
        XCTAssertEqual(envio.pendentes(historico).map(\.exercicios), [2])
        envio.desligar()
        XCTAssertTrue(envio.pendentes(historico).isEmpty)
    }
}
