import Foundation
import SwiftData

@Model
final class AIUsage {
    @Attribute(.unique) var id: UUID
    var agente: String
    var modelo: String
    var inputTokens: Int
    var outputTokens: Int
    var custoEstimado: Double
    var tipo: String
    var duracaoMs: Int
    var criadaEm: Date

    init(
        agente: String,
        modelo: String,
        inputTokens: Int = 0,
        outputTokens: Int = 0,
        custoEstimado: Double = 0,
        tipo: String = "chat",
        duracaoMs: Int = 0
    ) {
        self.id = UUID()
        self.agente = agente
        self.modelo = modelo
        self.inputTokens = inputTokens
        self.outputTokens = outputTokens
        self.custoEstimado = custoEstimado
        self.tipo = tipo
        self.duracaoMs = duracaoMs
        self.criadaEm = Date()
    }
}
