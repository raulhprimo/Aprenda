import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var appState: AppState
    @State private var perfil: [String: String] = [:]
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Avatar
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#84cc16")!.opacity(0.2))
                            .frame(width: 96, height: 96)

                        Text(initials)
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Color(hex: "#84cc16")!)
                    }

                    Text(perfil[PerfilChave.nome] ?? "Raul")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    if let ocupacao = perfil[PerfilChave.ocupacao], !ocupacao.isEmpty {
                        Text(ocupacao)
                            .foregroundStyle(.gray)
                    }
                }

                // Profile sections
                ProfileSection(title: "Identidade") {
                    ProfileField(label: "Nome", value: perfil[PerfilChave.nome])
                    ProfileField(label: "Ocupação", value: perfil[PerfilChave.ocupacao])
                    ProfileField(label: "Formação", value: perfil[PerfilChave.formacao])
                }

                ProfileSection(title: "Aprendizagem") {
                    ProfileField(label: "Estilo", value: perfil[PerfilChave.estiloAprendizagem]?.capitalized)
                    ProfileField(label: "Horas/dia", value: perfil[PerfilChave.horasDisponiveis].map { "\($0)h" })
                    ProfileField(label: "Horário", value: perfil[PerfilChave.horarioPreferido]?.capitalized)
                    ProfileField(label: "Dificuldades", value: perfil[PerfilChave.dificuldades]?.replacingOccurrences(of: ",", with: ", "))
                }

                ProfileSection(title: "Motivação") {
                    ProfileField(label: "Por quê", value: perfil[PerfilChave.porQueAprender])
                    ProfileField(label: "Objetivo", value: perfil[PerfilChave.objetivoCurto])
                    ProfileField(label: "Queixa", value: perfil[PerfilChave.principalQueixa])
                }

                // Sign out
                Button {
                    appState.signOut()
                } label: {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Sair da conta")
                    }
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(.top, 12)
            }
            .padding()
        }
        .background(Color.black)
        .navigationTitle("Perfil")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { loadPerfil() }
    }

    private var initials: String {
        let name = perfil[PerfilChave.nome] ?? "R"
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    private func loadPerfil() {
        let descriptor = FetchDescriptor<PerfilAprendiz>()
        guard let items = try? modelContext.fetch(descriptor) else { return }
        perfil = Dictionary(uniqueKeysWithValues: items.map { ($0.chave, $0.valor) })
    }
}

struct ProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)

            VStack(spacing: 8) {
                content()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
}

struct ProfileField: View {
    let label: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            HStack(alignment: .top) {
                Text(label)
                    .foregroundStyle(.gray)
                    .frame(width: 100, alignment: .leading)

                Text(value)
                    .foregroundStyle(.white)

                Spacer()
            }
            .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
    .environmentObject(AppState())
    .modelContainer(for: [PerfilAprendiz.self])
}
