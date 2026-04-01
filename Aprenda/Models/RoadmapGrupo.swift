import Foundation
import SwiftData

@Model
final class RoadmapGrupo {
    @Attribute(.unique) var id: UUID
    var area: Area?
    var nome: String
    var ordem: Int
    var cor: String

    @Relationship(deleteRule: .nullify, inverse: \Topico.grupo)
    var topicos: [Topico]

    init(nome: String, area: Area? = nil, ordem: Int = 0, cor: String = "#6366f1") {
        self.id = UUID()
        self.nome = nome
        self.area = area
        self.ordem = ordem
        self.cor = cor
        self.topicos = []
    }
}

@Model
final class TopicoDependencia {
    @Attribute(.unique) var id: UUID
    var topicoId: UUID
    var dependeDe: UUID

    init(topicoId: UUID, dependeDe: UUID) {
        self.id = UUID()
        self.topicoId = topicoId
        self.dependeDe = dependeDe
    }
}
