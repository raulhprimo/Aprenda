import SwiftUI
import SwiftData

@main
struct AprendaApp: App {
    @StateObject private var appState = AppState()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Area.self,
            Topico.self,
            RoadmapGrupo.self,
            TopicoDependencia.self,
            Sessao.self,
            Flashcard.self,
            FlashcardReview.self,
            PerfilAprendiz.self,
            Configuracao.self,
            ConversaMentor.self,
            MentorMemoria.self,
            Diagnostico.self,
            AIUsage.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
        .modelContainer(sharedModelContainer)
    }
}
