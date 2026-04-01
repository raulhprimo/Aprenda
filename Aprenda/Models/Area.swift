import Foundation
import SwiftData

enum Pilar: String, Codable, CaseIterable {
    case estabilidade
    case crescimento
    case curiosidade

    var label: String {
        switch self {
        case .estabilidade: return "Estabilidade"
        case .crescimento: return "Crescimento"
        case .curiosidade: return "Curiosidade"
        }
    }

    var icon: String {
        switch self {
        case .estabilidade: return "shield.fill"
        case .crescimento: return "arrow.up.right"
        case .curiosidade: return "sparkles"
        }
    }
}

@Model
final class Area {
    @Attribute(.unique) var id: UUID
    var codigo: String
    var nome: String
    var cor: String
    var icone: String
    var ativa: Bool
    var pilar: String?
    var criadaEm: Date
    var atualizadaEm: Date

    @Relationship(deleteRule: .cascade, inverse: \Topico.area)
    var topicos: [Topico]

    @Relationship(deleteRule: .cascade, inverse: \RoadmapGrupo.area)
    var grupos: [RoadmapGrupo]

    @Relationship(deleteRule: .cascade, inverse: \Sessao.area)
    var sessoes: [Sessao]

    @Relationship(deleteRule: .cascade, inverse: \Flashcard.area)
    var flashcards: [Flashcard]

    @Relationship(deleteRule: .cascade, inverse: \Diagnostico.area)
    var diagnosticos: [Diagnostico]

    init(
        codigo: String,
        nome: String,
        cor: String = "#84cc16",
        icone: String = "book.fill",
        ativa: Bool = true,
        pilar: String? = nil
    ) {
        self.id = UUID()
        self.codigo = codigo
        self.nome = nome
        self.cor = cor
        self.icone = icone
        self.ativa = ativa
        self.pilar = pilar
        self.criadaEm = Date()
        self.atualizadaEm = Date()
        self.topicos = []
        self.grupos = []
        self.sessoes = []
        self.flashcards = []
        self.diagnosticos = []
    }

    var pilarEnum: Pilar? {
        guard let pilar else { return nil }
        return Pilar(rawValue: pilar)
    }

    var corUI: Color {
        Color(hex: cor) ?? .accentColor
    }

    var topicosAtivos: [Topico] {
        topicos.sorted { $0.ordem < $1.ordem }
    }

    var progresso: Double {
        let total = topicos.count
        guard total > 0 else { return 0 }
        let dominados = topicos.filter { $0.status == .dominado }.count
        return Double(dominados) / Double(total)
    }
}
