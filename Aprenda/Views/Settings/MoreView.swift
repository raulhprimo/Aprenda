import SwiftUI

struct MoreView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                List {
                    Section {
                        NavigationLink {
                            ProfileView()
                        } label: {
                            MoreRow(icon: "person.fill", title: "Perfil", color: .blue)
                        }

                        NavigationLink {
                            AnalyticsView()
                        } label: {
                            MoreRow(icon: "chart.bar.fill", title: "Analytics", color: .purple)
                        }

                        NavigationLink {
                            DiagnosticoView()
                        } label: {
                            MoreRow(icon: "brain.fill", title: "Diagnóstico", color: .orange)
                        }

                        NavigationLink {
                            SistemaMView()
                        } label: {
                            MoreRow(icon: "circle.grid.3x3.fill", title: "Sistema M", color: .cyan)
                        }

                        NavigationLink {
                            MentorView()
                        } label: {
                            MoreRow(icon: "bubble.left.and.bubble.right.fill", title: "Mentor IA", color: Color(hex: "#84cc16")!)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.05))

                    Section {
                        NavigationLink {
                            SettingsView()
                        } label: {
                            MoreRow(icon: "gearshape.fill", title: "Configurações", color: .gray)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.05))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Mais")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct MoreRow: View {
    let icon: String
    let title: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(color)
                .cornerRadius(8)

            Text(title)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    MoreView()
}
