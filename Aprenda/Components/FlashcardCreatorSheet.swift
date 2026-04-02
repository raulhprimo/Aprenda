import SwiftUI
import SwiftData

struct FlashcardCreatorSheet: View {
    let sessao: Sessao
    let onDone: () -> Void

    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var cards: [(frente: String, verso: String)] = [("", "")]

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        Text("Crie flashcards da sua sessão")
                            .font(.subheadline.bold())
                            .foregroundStyle(DS.textPrimary)

                        ForEach(cards.indices, id: \.self) { index in
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Card \(index + 1)")
                                        .font(.caption.bold())
                                        .foregroundStyle(DS.textTertiary)
                                    Spacer()
                                    if cards.count > 1 {
                                        Button {
                                            cards.remove(at: index)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                                .foregroundStyle(DS.textTertiary)
                                        }
                                    }
                                }

                                TextField("Frente (pergunta)", text: Binding(
                                    get: { cards[index].frente },
                                    set: { cards[index].frente = $0 }
                                ))
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color(hex: "#27272a")!)
                                .cornerRadius(DS.radiusMd)
                                .foregroundStyle(DS.textPrimary)

                                TextField("Verso (resposta)", text: Binding(
                                    get: { cards[index].verso },
                                    set: { cards[index].verso = $0 }
                                ))
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color(hex: "#27272a")!)
                                .cornerRadius(DS.radiusMd)
                                .foregroundStyle(DS.textPrimary)
                            }
                            .padding(12)
                            .background(DS.surfaceBg)
                            .cornerRadius(DS.radiusXl)
                        }

                        Button {
                            cards.append(("", ""))
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus.circle")
                                Text("Mais um card")
                            }
                            .font(.caption)
                            .foregroundStyle(appState.accent)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Pular") { dismiss(); onDone() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") { saveCards() }
                        .disabled(validCards.isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }

    private var validCards: [(frente: String, verso: String)] {
        cards.filter {
            !$0.frente.trimmingCharacters(in: .whitespaces).isEmpty &&
            !$0.verso.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    private func saveCards() {
        for card in validCards {
            let flashcard = Flashcard(
                frente: card.frente.trimmingCharacters(in: .whitespaces),
                verso: card.verso.trimmingCharacters(in: .whitespaces),
                topico: sessao.topico,
                area: sessao.area,
                sessaoId: sessao.id
            )
            modelContext.insert(flashcard)
        }
        try? modelContext.save()
        HapticsService.success()
        dismiss()
        onDone()
    }
}

#Preview {
    FlashcardCreatorSheet(sessao: Sessao(duracaoMin: 25, pomodorosCompletos: 1)) {}
        .environmentObject(AppState())
        .modelContainer(for: [Flashcard.self])
}
