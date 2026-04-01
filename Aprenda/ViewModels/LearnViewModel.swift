import SwiftUI
import SwiftData

@MainActor
class LearnViewModel: ObservableObject {
    @Published var areas: [Area] = []
    @Published var showAddSheet = false
    @Published var newAreaNome = ""
    @Published var newAreaIcone = "book.fill"

    let iconOptions = [
        "book.fill", "laptopcomputer", "brain.head.profile", "paintbrush.fill",
        "music.note", "figure.run", "chart.bar.fill", "globe.americas.fill",
        "hammer.fill", "lightbulb.fill", "graduationcap.fill", "heart.fill",
        "star.fill", "flame.fill", "leaf.fill", "camera.fill",
        "pencil.and.ruler.fill", "wrench.and.screwdriver.fill", "atom",
        "function", "stethoscope", "banknote.fill", "airplane",
        "gamecontroller.fill", "theatermasks.fill"
    ]

    func loadAreas(context: ModelContext) {
        let descriptor = FetchDescriptor<Area>(
            predicate: #Predicate { $0.ativa == true },
            sortBy: [SortDescriptor(\.criadaEm, order: .reverse)]
        )
        areas = (try? context.fetch(descriptor)) ?? []
    }

    func addArea(context: ModelContext) {
        guard !newAreaNome.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let usedColors = areas.map { $0.cor }
        let cor = AreaColors.next(usedColors: usedColors)
        let codigo = newAreaNome.prefix(3).uppercased()

        let area = Area(
            codigo: codigo,
            nome: newAreaNome.trimmingCharacters(in: .whitespaces),
            cor: cor,
            icone: newAreaIcone
        )

        context.insert(area)
        try? context.save()

        areas.insert(area, at: 0)
        newAreaNome = ""
        newAreaIcone = "book.fill"
        showAddSheet = false
        HapticsService.success()
    }

    func removeArea(_ area: Area, context: ModelContext) {
        area.ativa = false
        area.atualizadaEm = Date()
        try? context.save()
        areas.removeAll { $0.id == area.id }
        HapticsService.medium()
    }

    func addTopico(to area: Area, nome: String, context: ModelContext) {
        guard !nome.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let topico = Topico(
            nome: nome.trimmingCharacters(in: .whitespaces),
            area: area,
            ordem: area.topicos.count
        )

        context.insert(topico)
        try? context.save()
        HapticsService.light()
    }
}
