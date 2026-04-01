import SwiftUI
import SwiftData

struct ReviewListView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ReviewViewModel()
    @State private var showReview = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if viewModel.cards.isEmpty {
                    emptyState
                } else if !showReview {
                    startReview
                } else {
                    reviewInterface
                }
            }
            .navigationTitle("Revisar")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.loadDueCards(context: modelContext)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: "#84cc16")!)

            Text("Tudo em dia!")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text("Nenhum flashcard para revisar agora.\nContinue estudando e crie novos cards.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.gray)
        }
    }

    private var startReview: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: "#84cc16")!)

            Text("\(viewModel.cards.count) flashcards")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("para revisar hoje")
                .foregroundStyle(.gray)

            Spacer()

            Button {
                showReview = true
                HapticsService.medium()
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Começar revisão")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(hex: "#84cc16")!)
                .foregroundStyle(.black)
                .cornerRadius(14)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private var reviewInterface: some View {
        VStack(spacing: 0) {
            // Progress
            VStack(spacing: 8) {
                ProgressView(value: viewModel.progressValue)
                    .tint(Color(hex: "#84cc16")!)

                HStack {
                    Text("\(viewModel.reviewedCount) revisados")
                    Spacer()
                    Text("\(viewModel.remaining) restantes")
                }
                .font(.caption)
                .foregroundStyle(.gray)
            }
            .padding()

            if viewModel.isComplete {
                reviewComplete
            } else if let card = viewModel.currentCard {
                flashcardView(card: card)
            }
        }
    }

    private func flashcardView(card: Flashcard) -> some View {
        VStack(spacing: 24) {
            Spacer()

            // Card
            VStack(spacing: 16) {
                if let area = card.area {
                    HStack {
                        Image(systemName: area.icone)
                        Text(area.nome)
                    }
                    .font(.caption)
                    .foregroundStyle(area.corUI)
                }

                Text(viewModel.isFlipped ? card.verso : card.frente)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(24)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(20)
                    .rotation3DEffect(
                        .degrees(viewModel.isFlipped ? 0 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .onTapGesture {
                        if !viewModel.isFlipped {
                            viewModel.flip()
                        }
                    }

                if !viewModel.isFlipped {
                    Text("Toque para revelar")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
            .padding(.horizontal)

            Spacer()

            // Rating buttons
            if viewModel.isFlipped {
                HStack(spacing: 12) {
                    ForEach(FSRSRating.allCases, id: \.rawValue) { rating in
                        Button {
                            viewModel.rate(rating, context: modelContext)
                        } label: {
                            VStack(spacing: 4) {
                                Text(rating.label)
                                    .font(.subheadline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(ratingColor(rating).opacity(0.15))
                            .foregroundStyle(ratingColor(rating))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private var reviewComplete: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "party.popper.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: "#84cc16")!)

            Text("Revisão completa!")
                .font(.title.bold())
                .foregroundStyle(.white)

            Text("\(viewModel.reviewedCount) flashcards revisados")
                .foregroundStyle(.gray)

            Spacer()

            Button {
                showReview = false
                viewModel.loadDueCards(context: modelContext)
            } label: {
                Text("Voltar")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(0.08))
                    .foregroundStyle(.white)
                    .cornerRadius(14)
            }
            .padding()
        }
    }

    private func ratingColor(_ rating: FSRSRating) -> Color {
        switch rating {
        case .again: return .red
        case .hard: return .orange
        case .good: return .blue
        case .easy: return .green
        }
    }
}

#Preview {
    ReviewListView()
        .modelContainer(for: [Flashcard.self, FlashcardReview.self, Area.self])
}
