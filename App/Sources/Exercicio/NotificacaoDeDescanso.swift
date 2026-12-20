import Foundation
import UserNotifications

/// A notificação local do descanso, para o app em segundo plano.
///
/// Uma só pendente por vez: ao agendar nova, a anterior sai. Ao pular, ajustar,
/// terminar ou sair do exercício, cancela.
enum NotificacaoDeDescanso {
    private static let identificador = "libertyx.descanso"

    /// Pede permissão na primeira vez (o sistema ignora nas vezes seguintes).
    /// No modo captura nada é pedido: a captura não pode abrir o alerta do sistema.
    static func pedirPermissao() {
        guard !ModoCaptura.estaLigado else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    /// "Descanso acabou — hora da série 3 de 4" quando o descanso chega ao fim.
    static func agendar(fimDoDescanso: Date, serie: Int, total: Int, comSom: Bool) {
        guard !ModoCaptura.estaLigado else { return }
        let segundos = fimDoDescanso.timeIntervalSinceNow
        guard segundos > 0 else { return }

        // O bipe do app toca no fone e no silencioso; a notificação só tem
        // som próprio se o bipe não pôde ser preparado (senão seriam dois).
        let comBipe = comSom && SomDoDescanso.agendar(fim: fimDoDescanso)

        let conteudo = UNMutableNotificationContent()
        conteudo.title = "Descanso acabou"
        conteudo.body = "Hora da série \(serie) de \(total)"
        conteudo.sound = comBipe || !comSom ? nil : .default

        let gatilho = UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
        let pedido = UNNotificationRequest(identifier: identificador, content: conteudo, trigger: gatilho)
        UNUserNotificationCenter.current().add(pedido) { erro in
            if let erro {
                print("NotificacaoDeDescanso: \(erro.localizedDescription)")
            }
        }
    }

    /// Pular, ajustar, desfazer, sair: some a notificação e para o bipe.
    static func cancelar() {
        SomDoDescanso.cancelar()
        cancelarSoANotificacao()
    }

    /// O descanso acabou com o app aberto: a notificação sai, mas o bipe
    /// agendado para este mesmo instante continua (antes ele era cortado aqui).
    static func cancelarSoANotificacao() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identificador])
    }
}