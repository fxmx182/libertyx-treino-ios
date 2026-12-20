import AVFoundation

/// O bipe do fim do descanso, tocado pelo próprio app: sai no fone e também com
/// o iPhone no silencioso ou com a tela bloqueada (modo de fundo "audio").
///
/// Enquanto o descanso corre, um áudio mudo em laço mantém o app acordado; a
/// música de outros apps continua tocando (`mixWithOthers`) e só abaixa durante
/// o bipe (`duckOthers`). Ao fim do bipe, ou ao cancelar, a sessão de áudio é
/// devolvida e a música volta ao volume normal.
enum SomDoDescanso {
    private static var mudo: AVAudioPlayer?
    private static var bipe: AVAudioPlayer?
    private static var aoFim: DispatchWorkItem?
    private static var depoisDoBipe: DispatchWorkItem?

    /// Agenda o bipe para `fim`. Devolve `false` se o áudio não pôde ser
    /// preparado (aí a notificação toca o som dela).
    @discardableResult
    static func agendar(fim: Date) -> Bool {
        cancelar()
        let segundos = fim.timeIntervalSinceNow
        guard segundos > 0 else { return false }
        do {
            let sessao = AVAudioSession.sharedInstance()
            try sessao.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try sessao.setActive(true)
            let mudo = try AVAudioPlayer(data: SomGerado.silencio())
            mudo.numberOfLoops = -1
            mudo.play()
            let bipe = try AVAudioPlayer(data: SomGerado.bipes())
            bipe.prepareToPlay()
            self.mudo = mudo
            self.bipe = bipe
        } catch {
            print("SomDoDescanso: \(error.localizedDescription)")
            cancelar()
            return false
        }
        let tarefa = DispatchWorkItem { tocarBipe() }
        aoFim = tarefa
        DispatchQueue.main.asyncAfter(deadline: .now() + segundos, execute: tarefa)
        return true
    }

    static func cancelar() {
        aoFim?.cancel()
        aoFim = nil
        depoisDoBipe?.cancel()
        depoisDoBipe = nil
        mudo?.stop()
        mudo = nil
        bipe?.stop()
        bipe = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private static func tocarBipe() {
        guard let bipe else { return }
        let sessao = AVAudioSession.sharedInstance()
        try? sessao.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
        try? sessao.setActive(true)
        bipe.currentTime = 0
        bipe.play()
        let encerrar = DispatchWorkItem { cancelar() }
        depoisDoBipe = encerrar
        DispatchQueue.main.asyncAfter(deadline: .now() + bipe.duration + 0.4, execute: encerrar)
    }
}

/// Os sons em WAV gerados na hora (nada de arquivo de áudio no app).
enum SomGerado {
    private static let taxa = 44_100

    /// Um segundo de silêncio, para o laço que mantém o app acordado.
    static func silencio() -> Data {
        wav([Int16](repeating: 0, count: taxa))
    }

    /// Dois bipes curtos e um longo mais agudo: "acabou o descanso".
    static func bipes() -> Data {
        var amostras: [Int16] = []
        for (frequencia, duracao) in [(880.0, 0.15), (880.0, 0.15), (1320.0, 0.40)] {
            amostras += tom(frequencia: frequencia, duracao: duracao)
            amostras += [Int16](repeating: 0, count: Int(Double(taxa) * 0.12))
        }
        return wav(amostras)
    }

    private static func tom(frequencia: Double, duracao: Double) -> [Int16] {
        let total = Int(Double(taxa) * duracao)
        let rampa = Double(taxa) * 0.01  // 10 ms de entrada e saída, sem estalo
        return (0..<total).map { i in
            let t = Double(i) / Double(taxa)
            let envelope = min(1, Double(i) / rampa, Double(total - i) / rampa)
            return Int16(sin(2 * .pi * frequencia * t) * envelope * 0.7 * Double(Int16.max))
        }
    }

    /// PCM 16 bits, mono.
    private static func wav(_ amostras: [Int16]) -> Data {
        var dados = Data()
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { dados.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { dados.append(contentsOf: $0) } }
        let bytes = UInt32(amostras.count * 2)
        dados.append(contentsOf: Array("RIFF".utf8)); u32(36 + bytes)
        dados.append(contentsOf: Array("WAVE".utf8))
        dados.append(contentsOf: Array("fmt ".utf8)); u32(16)
        u16(1); u16(1); u32(UInt32(taxa)); u32(UInt32(taxa * 2)); u16(2); u16(16)
        dados.append(contentsOf: Array("data".utf8)); u32(bytes)
        for amostra in amostras { u16(UInt16(bitPattern: amostra)) }
        return dados
    }
}
