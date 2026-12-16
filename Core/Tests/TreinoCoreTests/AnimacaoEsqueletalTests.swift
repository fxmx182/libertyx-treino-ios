import XCTest
@testable import TreinoCore

/// Os 16 JSON reais da 007h decodificam, interpolam em laco, tratam o osso
/// constante e o slerp pelo caminho curto.
final class AnimacaoEsqueletalTests: XCTestCase {
    private func pastaAnimacoes() throws -> URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("App/Resources/Animacoes")
            if FileManager.default.fileExists(atPath: pasta.path) { return pasta }
        }
        throw XCTSkip("pasta App/Resources/Animacoes nao encontrada")
    }

    private func carregar(_ nome: String) throws -> AnimacaoEsqueletal {
        let dados = try Data(contentsOf: pastaAnimacoes().appendingPathComponent(nome))
        return try JSONDecoder().decode(AnimacaoEsqueletal.self, from: dados)
    }

    func testDecodificarOs16ArquivosReais() throws {
        let arquivos = try FileManager.default
            .contentsOfDirectory(atPath: pastaAnimacoes().path)
            .filter { $0.hasPrefix("anim-") && $0.hasSuffix(".json") }
            .sorted()
        XCTAssertEqual(arquivos.count, 16, "esperava 16 JSON de animacao")
        let decoder = JSONDecoder()
        for arquivo in arquivos {
            let dados = try Data(contentsOf: pastaAnimacoes().appendingPathComponent(arquivo))
            let animacao = try decoder.decode(AnimacaoEsqueletal.self, from: dados)
            XCTAssertEqual(animacao.fps, 30, "\(arquivo): fps esperado 30")
            XCTAssertGreaterThan(animacao.quadros, 1, "\(arquivo): poucos quadros")
            XCTAssertFalse(animacao.ossos.isEmpty, "\(arquivo): sem ossos")
            for osso in animacao.ossos {
                XCTAssertEqual(osso.t.count, osso.q.count, "\(arquivo)/\(osso.nome): t e q com tamanhos diferentes")
                XCTAssertEqual(osso.t.count, osso.constante ? 1 : animacao.quadros,
                               "\(arquivo)/\(osso.nome): numero de quadros errado")
            }
        }
    }

    func testLacoVoltaAoQuadroZero() throws {
        let animacao = try carregar("anim-rosca-direta-mulher.json")
        XCTAssertEqual(animacao.duracao, Double(animacao.quadros) / Double(animacao.fps))
        let noZero = animacao.transformacoes(em: 0)
        func conferir(_ tempo: Double, _ mensagem: String) throws {
            let dado = animacao.transformacoes(em: tempo)
            XCTAssertEqual(dado.count, noZero.count, mensagem)
            for osso in animacao.ossos {
                let a = try XCTUnwrap(dado[osso.id], mensagem)
                let b = try XCTUnwrap(noZero[osso.id], mensagem)
                XCTAssertEqual(a.t, b.t, mensagem)
                XCTAssertEqual(a.q, b.q, mensagem)
            }
        }
        try conferir(animacao.duracao, "tempo = duracao deve cair no quadro 0")
        try conferir(2 * animacao.duracao, "duas duracoes devem cair no quadro 0")
        // Tempo negativo entra pelo fim do laco: mesmo quadro do tempo "um
        // quadro antes do fim".
        let negativo = animacao.transformacoes(em: -1.0 / Double(animacao.fps))
        let antesDoFim = animacao.transformacoes(em: animacao.duracao - 1.0 / Double(animacao.fps))
        XCTAssertEqual(negativo.count, antesDoFim.count, "tempo negativo entra pelo fim do laco")
        for osso in animacao.ossos {
            XCTAssertEqual(negativo[osso.id]?.t, antesDoFim[osso.id]?.t, "tempo negativo equivale ao fim do laco")
            XCTAssertEqual(negativo[osso.id]?.q, antesDoFim[osso.id]?.q, "tempo negativo equivale ao fim do laco")
        }
    }

    func testMeioCaminhoEntreDoisQuadros() throws {
        let animacao = try carregar("anim-remada-curvada-homem.json")
        let osso = animacao.ossos.first { !$0.constante }
        XCTAssertNotNil(osso, "precisa de um osso animado")
        let ossoAqui = try XCTUnwrap(osso)
        let esperado = animacao.transformacoes(em: 0.5 / Double(animacao.fps))
        let dado = try XCTUnwrap(esperado[ossoAqui.id])
        // Metade entre o quadro 0 e o 1: lerp na translacao, slerp no giro.
        let tEsperado = ossoAqui.t[0] + (ossoAqui.t[1] - ossoAqui.t[0]) * 0.5
        let qEsperado = Quaternio.slerp(ossoAqui.q[0], ossoAqui.q[1], 0.5)
        XCTAssertEqual(dado.t, tEsperado)
        XCTAssertEqual(dado.q, qEsperado)
    }

    func testSlerpPeloCaminhoCurto() {
        // Dois giros de +/-170 graus em torno de X: produto escalar negativo.
        // O caminho curto passa pelos 180 graus (0, 1, 0, 0); a media "ingenua"
        // dos dois quaternions daria a identidade — por isso a resposta certa
        // prova que o slerp inverte o caminho.
        let angulo = 85 * Double.pi / 180
        let a = Quaternio(cos(angulo), sin(angulo), 0, 0)
        let b = Quaternio(cos(angulo), -sin(angulo), 0, 0)
        let meio = Quaternio.slerp(a, b, 0.5)
        XCTAssertLessThan(meio.w.magnitude, 1e-9, "metade do caminho curto e 180 graus")
        XCTAssertLessThan((meio.x - 1).magnitude, 1e-9)
        XCTAssertEqual(meio.y, 0, accuracy: 1e-9)
        XCTAssertEqual(meio.z, 0, accuracy: 1e-9)
    }

    func testOssoConstanteDevolveSempreOUnicoQuadro() throws {
        let animacao = try carregar("anim-supino-reto-mulher.json")
        let osso = animacao.ossos.first { $0.constante }
        let ossoAqui = try XCTUnwrap(osso, "esperava um osso constante no JSON")
        for tempo in [0, animacao.duracao / 3, animacao.duracao / 2, animacao.duracao] {
            let dado = try XCTUnwrap(animacao.transformacoes(em: tempo)[ossoAqui.id])
            XCTAssertEqual(dado.t, ossoAqui.t[0])
            XCTAssertEqual(dado.q, ossoAqui.q[0])
        }
    }
}