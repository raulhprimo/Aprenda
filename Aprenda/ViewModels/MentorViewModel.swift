import SwiftUI
import SwiftData

@MainActor
class MentorViewModel: ObservableObject {
    @Published var conversations: [ConversaMentor] = []
    @Published var currentConversation: ConversaMentor?
    @Published var inputText = ""
    @Published var isLoading = false
    @Published var error: String?
    @Published var tecnicaAtiva: TecnicaEstudo?

    private let api = MentorAPIService.shared

    func loadConversations(context: ModelContext) {
        let descriptor = FetchDescriptor<ConversaMentor>(
            sortBy: [SortDescriptor(\.atualizadaEm, order: .reverse)]
        )
        conversations = (try? context.fetch(descriptor)) ?? []
    }

    func createConversation(context: ModelContext) {
        let conversa = ConversaMentor(titulo: "Nova conversa")
        context.insert(conversa)
        try? context.save()
        currentConversation = conversa
        conversations.insert(conversa, at: 0)
    }

    func sendMessage(context: ModelContext) {
        guard !inputText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard let conversa = currentConversation else { return }

        let userMessage = inputText
        inputText = ""

        conversa.addMensagem(role: "user", content: userMessage)
        try? context.save()

        isLoading = true

        Task {
            do {
                let apiMessages = conversa.mensagens.suffix(20).map {
                    MentorMessage(role: $0.role, content: $0.content)
                }
                let response = try await api.sendMessage(
                    messages: apiMessages,
                    tecnicaPrompt: tecnicaAtiva?.prompt
                )
                conversa.addMensagem(role: "assistant", content: response.text)

                // Update title from first exchange
                if conversa.mensagens.count <= 2 {
                    conversa.titulo = String(userMessage.prefix(50))
                }

                try? context.save()
            } catch {
                self.error = error.localizedDescription
                conversa.addMensagem(
                    role: "assistant",
                    content: "Desculpe, não consegui responder. Verifique sua conexão e tente novamente."
                )
                try? context.save()
            }
            isLoading = false
        }
    }

    func deleteConversation(_ conversa: ConversaMentor, context: ModelContext) {
        context.delete(conversa)
        try? context.save()
        conversations.removeAll { $0.id == conversa.id }
        if currentConversation?.id == conversa.id {
            currentConversation = nil
        }
    }
}
