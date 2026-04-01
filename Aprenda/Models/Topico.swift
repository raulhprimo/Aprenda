import Foundation
import SwiftData

enum StatusTopico: String, Codable, CaseIterable {
    case naoIniciado = "nao_iniciado"
    case emAndamento = "em_andamento"
    case revisando
    case dominado

    var label: String {
        switch self {
        case .naoIniciado: return "Não iniciado"
        case .emAndamento: return "Em andamento"
        case .revisando: return "Revisando"
        case .dominado: return "Dominado"
        }
    }

    var icon: String {
        switch self {
        case .naoIniciado: return "circle"
        case .emAndamento: return "circle.lefthalf.filled"
        case .revisando: return "arrow.clockwise.circle.fill"
        case .dominado: return "checkmark.circle.fill"
        }
    }

    var color: String {
        switch self {
        case .naoIniciado: return "secondary"
        case .emAndamento: return "blue"
        case .revisando: return "orange"
        case .dominado: return "green"
        }
    }
}

@Model
final class Topico {
    @Attribute(.unique) var id: UUID
    var area: Area?
    var grupo: RoadmapGrupo?
    var nome: String
    var descricao: String?
    var ordem: Int
    var statusRaw: String
    var criadoEm: Date

    @Relationship(deleteRule: .cascade, inverse: \Sessao.topico)
    var sessoes: [Sessao]

    @Relationship(deleteRule: .cascade, inverse: \Flashcard.topico)
    var flashcards: [Flashcard]

    init(
        nome: String,
        area: Area? = nil,
        grupo: RoadmapGrupo? = nil,
        descricao: String? = nil,
        ordem: Int = 0
    ) {
        self.id = UUID()
        self.nome = nome
        self.area = area
        self.grupo = grupo
        self.descricao = descricao
        self.ordem = ordem
        self.statusRaw = StatusTopico.naoIniciado.rawValue
        self.criadoEm = Date()
        self.sessoes = []
        self.flashcards = []
    }

    var status: StatusTopico {
        get { StatusTopico(rawValue: statusRaw) ?? .naoIniciado }
        set { statusRaw = newValue.rawValue }
    }
}
