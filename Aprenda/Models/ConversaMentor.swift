import Foundation
import SwiftData

struct MensagemChat: Codable, Identifiable {
    var id: UUID = UUID()
    var role: String // "user" or "assistant"
    var content: String
    var timestamp: Date = Date()
}

@Model
final class ConversaMentor {
    @Attribute(.unique) var id: UUID
    var titulo: String
    var mensagensJSON: Data?
    var criadaEm: Date
    var atualizadaEm: Date

    init(titulo: String = "Nova conversa") {
        self.id = UUID()
        self.titulo = titulo
        self.criadaEm = Date()
        self.atualizadaEm = Date()
    }

    var mensagens: [MensagemChat] {
        get {
            guard let data = mensagensJSON else { return [] }
            return (try? JSONDecoder().decode([MensagemChat].self, from: data)) ?? []
        }
        set {
            mensagensJSON = try? JSONEncoder().encode(newValue)
            atualizadaEm = Date()
        }
    }

    func addMensagem(role: String, content: String) {
        var msgs = mensagens
        msgs.append(MensagemChat(role: role, content: content))
        mensagens = msgs
    }
}

@Model
final class MentorMemoria {
    @Attribute(.unique) var id: UUID
    var tipo: String // insight, dificuldade, preferencia, progresso, resumo
    var conteudo: String
    var contexto: String?
    var criadaEm: Date

    init(tipo: String, conteudo: String, contexto: String? = nil) {
        self.id = UUID()
        self.tipo = tipo
        self.conteudo = conteudo
        self.contexto = contexto
        self.criadaEm = Date()
    }
}
