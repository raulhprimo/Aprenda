import Foundation
import SwiftData

@Model
final class Configuracao {
    @Attribute(.unique) var chave: String
    var valor: String

    init(chave: String, valor: String) {
        self.chave = chave
        self.valor = valor
    }
}

enum ConfigChave {
    static let onboardingCompleto = "onboarding_completo"
    static let temaPrincipal = "tema_cor"
    static let pomodoroMinutos = "pomodoro_minutos"
    static let notificacoesAtivas = "notificacoes_ativas"
}
