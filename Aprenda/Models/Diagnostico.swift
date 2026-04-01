import Foundation
import SwiftData

@Model
final class Diagnostico {
    @Attribute(.unique) var id: UUID
    var area: Area?
    var subarea: String?
    var nota: Int // 1-5
    var respondidoEm: Date

    init(area: Area? = nil, subarea: String? = nil, nota: Int) {
        self.id = UUID()
        self.area = area
        self.subarea = subarea
        self.nota = nota
        self.respondidoEm = Date()
    }
}
