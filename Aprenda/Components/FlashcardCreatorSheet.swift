import SwiftUI
import SwiftData

struct FlashcardCreatorSheet: View {
    let sessao: Sessao
    let onDone: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var cards: [(frente: String, verso: String)] = [("", "")]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        Text("Crie flashcards da sua sessão")
                            .font(.headline)
                            .foregroundStyle(.white)

                        ForEach(cards.indices, id: \.self) { index in
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Card \(index + 1)")
                                        .font(.caption.bold())
                                        .foregroundStyle(.gray)

                                    Spacer()

                                    if cards.count > 1 {
                                        Button {
                                            cards.remove(at: index)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.gray)
                                        }
                                    }
                                }

                                TextField("Frente (pergunta)", text: Binding(
                                    get: { cards[index].frente },
                                    set: { cards[index].frente = $0 }
                                ))
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(8)
                                .foregroundStyle(.white)

                                TextField("Verso (resposta)", text: Binding(
                                    get: { cards[index].verso },
                                    set: { cards[index].verso = $0 }
                                ))
                                .textFieldStyle(.plain)
                                .padding(10)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(8)
                                .foregroundStyle(.white)
                            }
                            .padding()
                            .background(Color.white.opacity(0.03))
                            .cornerRadius(12)
                        }

                        Button {
                            cards.append(("", ""))
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Mais um card")
                            }
                            .foregroundStyle(Color(hex: "#84cc16")!)
                        }
                        .padding(.top, 4)
                    }
                    .padding()
                }
            }
            .navigationTitle("Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Pular") {
                        dismiss()
                        onDone()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        saveCards()
                    }
                    .disabled(validCards.isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }

    private var validCards: [(frente: String, verso: String)] {
        cards.filter { !$0.frente.trimmingCharacters(in: .whitespaces).isEmpty &&
                       !$0.verso.trimmingCharacters(in: .whitespaces).isEmpty }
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
    FlashcardCreatorSheet(
        sessao: Sessao(duracaoMin: 25, pomodorosCompletos: 1)
    ) {}
    .modelContainer(for: [Flashcard.self])
}
