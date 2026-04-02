import SwiftUI
import SwiftData

struct DiagnosticoView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.modelContext) private var modelContext

    @Query(filter: #Predicate<Area> { $0.ativa == true }, sort: \Area.nome)
    private var areas: [Area]

    @State private var notas: [UUID: Int] = [:]
    @State private var saved = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "brain.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(appState.accent)

                    Text("Autoavaliação")
                        .font(.title3.bold())
                        .foregroundStyle(DS.textPrimary)

                    Text("Avalie seu conhecimento de 1 a 5")
                        .font(.caption)
                        .foregroundStyle(DS.textSecondary)
                }

                ForEach(areas) { area in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Circle().fill(area.corUI).frame(width: 8, height: 8)
                            Text(area.nome)
                                .font(.subheadline.bold())
                                .foregroundStyle(DS.textPrimary)
                        }

                        HStack(spacing: 6) {
                            ForEach(1...5, id: \.self) { nota in
                                Button {
                                    notas[area.id] = nota
                                    HapticsService.selection()
                                } label: {
                                    Text("\(nota)")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            notas[area.id] == nota
                                                ? area.corUI.opacity(0.15) : DS.surfaceBg
                                        )
                                        .foregroundStyle(
                                            notas[area.id] == nota
                                                ? area.corUI : DS.textPrimary
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: DS.radiusLg)
                                                .stroke(
                                                    notas[area.id] == nota
                                                        ? area.corUI.opacity(0.3) : DS.border,
                                                    lineWidth: 1
                                                )
                                        )
                                        .cornerRadius(DS.radiusLg)
                                }
                            }
                        }

                        HStack {
                            Text("Iniciante").font(.system(size: 9)).foregroundStyle(DS.textTertiary)
                            Spacer()
                            Text("Avançado").font(.system(size: 9)).foregroundStyle(DS.textTertiary)
                        }
                    }
                    .padding(16)
                    .background(DS.surfaceBg)
                    .overlay(RoundedRectangle(cornerRadius: DS.radiusXl).stroke(DS.border))
                    .cornerRadius(DS.radiusXl)
                }

                Button {
                    saveDiagnostico()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: saved ? "checkmark" : "square.and.arrow.down")
                        Text(saved ? "Salvo!" : "Salvar diagnóstico")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(notas.isEmpty ? Color.gray.opacity(0.3) : Color(hex: "#4f46e5")!)
                    .foregroundStyle(.white)
                    .cornerRadius(DS.radiusLg)
                }
                .disabled(notas.isEmpty)
            }
            .padding()
        }
        .background(DS.bg)
        .navigationTitle("Diagnóstico")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { loadExisting() }
    }

    private func loadExisting() {
        let descriptor = FetchDescriptor<Diagnostico>()
        guard let items = try? modelContext.fetch(descriptor) else { return }
        for item in items {
            if let area = item.area { notas[area.id] = item.nota }
        }
    }

    private func saveDiagnostico() {
        for (areaId, nota) in notas {
            let area = areas.first { $0.id == areaId }
            let diag = Diagnostico(area: area, nota: nota)
            modelContext.insert(diag)
        }
        try? modelContext.save()
        saved = true
        HapticsService.success()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { saved = false }
    }
}

#Preview {
    NavigationStack { DiagnosticoView() }
        .environmentObject(AppState())
        .modelContainer(for: [Area.self, Diagnostico.self])
}
