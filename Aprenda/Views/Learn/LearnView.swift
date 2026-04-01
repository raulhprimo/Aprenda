import SwiftUI
import SwiftData

struct LearnView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = LearnViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        if viewModel.areas.isEmpty {
                            emptyState
                        } else {
                            ForEach(viewModel.areas) { area in
                                NavigationLink(destination: AreaDetailView(area: area)) {
                                    AreaCard(area: area)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Aprender")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color(hex: "#84cc16")!)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddAreaSheet(viewModel: viewModel)
            }
        }
        .onAppear {
            viewModel.loadAreas(context: modelContext)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 80)

            Image(systemName: "plus.circle.dashed")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: "#84cc16")!)

            Text("Nenhum assunto ainda")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text("Adicione o que você quer aprender.\nQualquer coisa: programação, idiomas, música...")
                .multilineTextAlignment(.center)
                .foregroundStyle(.gray)

            Button {
                viewModel.showAddSheet = true
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text("Adicionar assunto")
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color(hex: "#84cc16")!)
                .foregroundStyle(.black)
                .cornerRadius(12)
            }
            .padding(.top, 8)
        }
    }
}

// MARK: - Area Card

struct AreaCard: View {
    let area: Area

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: area.icone)
                    .font(.title2)
                    .foregroundStyle(area.corUI)

                VStack(alignment: .leading, spacing: 2) {
                    Text(area.nome)
                        .font(.headline)
                        .foregroundStyle(.white)

                    Text("\(area.topicos.count) tópicos")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.gray)
            }

            if !area.topicos.isEmpty {
                ProgressView(value: area.progresso)
                    .tint(area.corUI)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

// MARK: - Add Area Sheet

struct AddAreaSheet: View {
    @ObservedObject var viewModel: LearnViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 24) {
                    TextField("Nome do assunto", text: $viewModel.newAreaNome)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                        .foregroundStyle(.white)
                        .font(.title3)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ícone")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                            ForEach(viewModel.iconOptions, id: \.self) { icon in
                                Button {
                                    viewModel.newAreaIcone = icon
                                    HapticsService.selection()
                                } label: {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .frame(width: 48, height: 48)
                                        .background(
                                            viewModel.newAreaIcone == icon
                                                ? Color(hex: "#84cc16")!.opacity(0.2)
                                                : Color.white.opacity(0.05)
                                        )
                                        .foregroundStyle(
                                            viewModel.newAreaIcone == icon
                                                ? Color(hex: "#84cc16")!
                                                : .white
                                        )
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }

                    Spacer()

                    Button {
                        viewModel.addArea(context: modelContext)
                        dismiss()
                    } label: {
                        Text("Adicionar")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                viewModel.newAreaNome.isEmpty
                                    ? Color.gray
                                    : Color(hex: "#84cc16")!
                            )
                            .foregroundStyle(.black)
                            .cornerRadius(14)
                    }
                    .disabled(viewModel.newAreaNome.isEmpty)
                }
                .padding()
            }
            .navigationTitle("Novo assunto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    LearnView()
        .modelContainer(for: [Area.self, Topico.self])
}
