import SwiftUI
import SwiftData

struct DiagnosticoView: View {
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
                        .font(.system(size: 40))
                        .foregroundStyle(Color(hex: "#84cc16")!)

                    Text("Autoavaliação")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text("Avalie seu conhecimento em cada assunto de 1 a 5")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                }

                ForEach(areas) { area in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: area.icone)
                                .foregroundStyle(area.corUI)
                            Text(area.nome)
                                .font(.headline)
                                .foregroundStyle(.white)
                        }

                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { nota in
                                Button {
                                    notas[area.id] = nota
                                    HapticsService.selection()
                                } label: {
                                    Text("\(nota)")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(
                                            notas[area.id] == nota
                                                ? area.corUI.opacity(0.2)
                                                : Color.white.opacity(0.05)
                                        )
                                        .foregroundStyle(
                                            notas[area.id] == nota
                                                ? area.corUI
                                                : .white
                                        )
                                        .cornerRadius(10)
                                }
                            }
                        }

                        HStack {
                            Text("Iniciante")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                            Spacer()
                            Text("Avançado")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                }

                Button {
                    saveDiagnostico()
                } label: {
                    HStack {
                        Image(systemName: saved ? "checkmark" : "square.and.arrow.down")
                        Text(saved ? "Salvo!" : "Salvar diagnóstico")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#84cc16")!)
                    .foregroundStyle(.black)
                    .cornerRadius(14)
                }
                .disabled(notas.isEmpty)
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Diagnóstico")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { loadExisting() }
    }

    private func loadExisting() {
        let descriptor = FetchDescriptor<Diagnostico>()
        guard let items = try? modelContext.fetch(descriptor) else { return }
        for item in items {
            if let area = item.area {
                notas[area.id] = item.nota
            }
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

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            saved = false
        }
    }
}

#Preview {
    NavigationStack {
        DiagnosticoView()
    }
    .modelContainer(for: [Area.self, Diagnostico.self])
}
