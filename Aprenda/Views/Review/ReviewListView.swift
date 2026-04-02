import SwiftUI
import SwiftData

struct ReviewListView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ReviewViewModel()
    @State private var showReview = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.bg.ignoresSafeArea()

                if viewModel.cards.isEmpty {
                    emptyState
                } else if !showReview {
                    startReview
                } else {
                    reviewInterface
                }
            }
            .navigationTitle("Review")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            viewModel.loadDueCards(context: modelContext)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundStyle(appState.accent)

            Text("Tudo em dia!")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            Text("Nenhum flashcard para revisar agora.\nContinue estudando e crie novos cards.")
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .foregroundStyle(DS.textSecondary)
        }
    }

    private var startReview: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 52))
                .foregroundStyle(appState.accent)

            Text("\(viewModel.cards.count)")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(DS.textPrimary)

            Text("flashcards para revisar")
                .foregroundStyle(DS.textSecondary)

            Spacer()

            Button {
                showReview = true
                HapticsService.medium()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                    Text("Começar revisão")
                }
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(hex: "#4f46e5")!)
                .foregroundStyle(.white)
                .cornerRadius(DS.radiusLg)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
    }

    private var reviewInterface: some View {
        VStack(spacing: 0) {
            // Progress
            VStack(spacing: 6) {
                ProgressView(value: viewModel.progressValue)
                    .tint(appState.accent)

                HStack {
                    Text("\(viewModel.reviewedCount) revisados")
                    Spacer()
                    Text("\(viewModel.remaining) restantes")
                }
                .font(.caption2)
                .foregroundStyle(DS.textTertiary)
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

            VStack(spacing: 12) {
                if let area = card.area {
                    HStack(spacing: 6) {
                        Circle().fill(area.corUI).frame(width: 6, height: 6)
                        Text(area.nome)
                    }
                    .font(.caption)
                    .foregroundStyle(area.corUI)
                }

                Text(viewModel.isFlipped ? card.verso : card.frente)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(DS.textPrimary)
                    .padding(24)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .background(Color(hex: "#27272a")!)
                    .overlay(
                        RoundedRectangle(cornerRadius: DS.radius2xl)
                            .stroke(DS.border, lineWidth: 1)
                    )
                    .cornerRadius(DS.radius2xl)
                    .onTapGesture {
                        if !viewModel.isFlipped { viewModel.flip() }
                    }

                if !viewModel.isFlipped {
                    Text("Toque para revelar")
                        .font(.caption)
                        .foregroundStyle(DS.textMuted)
                }
            }
            .padding(.horizontal)

            Spacer()

            if viewModel.isFlipped {
                HStack(spacing: 10) {
                    ForEach(FSRSRating.allCases, id: \.rawValue) { rating in
                        Button {
                            viewModel.rate(rating, context: modelContext)
                        } label: {
                            Text(rating.label)
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(ratingColor(rating).opacity(0.15))
                                .foregroundStyle(ratingColor(rating))
                                .overlay(
                                    RoundedRectangle(cornerRadius: DS.radiusLg)
                                        .stroke(ratingColor(rating).opacity(0.3), lineWidth: 1)
                                )
                                .cornerRadius(DS.radiusLg)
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

            Text("🎉")
                .font(.system(size: 56))

            Text("Revisão completa!")
                .font(.title2.bold())
                .foregroundStyle(DS.textPrimary)

            Text("\(viewModel.reviewedCount) flashcards revisados")
                .foregroundStyle(DS.textSecondary)

            Spacer()

            Button {
                showReview = false
                viewModel.loadDueCards(context: modelContext)
            } label: {
                Text("Voltar")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(DS.surfaceBg)
                    .foregroundStyle(DS.textPrimary)
                    .cornerRadius(DS.radiusLg)
            }
            .padding()
        }
    }

    private func ratingColor(_ rating: FSRSRating) -> Color {
        switch rating {
        case .again: return DS.destructive
        case .hard: return .orange
        case .good: return Color(hex: "#6366f1")!
        case .easy: return DS.success
        }
    }
}

#Preview {
    ReviewListView()
        .environmentObject(AppState())
        .modelContainer(for: [Flashcard.self, FlashcardReview.self, Area.self])
}
