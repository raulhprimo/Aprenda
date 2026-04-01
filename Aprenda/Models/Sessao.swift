import Foundation
import SwiftData

@Model
final class Sessao {
    @Attribute(.unique) var id: UUID
    var topico: Topico?
    var area: Area?
    var duracaoMin: Int
    var notasMd: String?
    var pomodorosCompletos: Int
    var criadaEm: Date

    init(
        topico: Topico? = nil,
        area: Area? = nil,
        duracaoMin: Int = 0,
        notasMd: String? = nil,
        pomodorosCompletos: Int = 0
    ) {
        self.id = UUID()
        self.topico = topico
        self.area = area
        self.duracaoMin = duracaoMin
        self.notasMd = notasMd
        self.pomodorosCompletos = pomodorosCompletos
        self.criadaEm = Date()
    }
}
