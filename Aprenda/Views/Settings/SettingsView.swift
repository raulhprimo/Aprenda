import SwiftUI

struct SettingsView: View {
    @AppStorage("pomodoroDuration") private var pomodoroDuration = 25
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            List {
                Section("Timer Pomodoro") {
                    Picker("Duração padrão", selection: $pomodoroDuration) {
                        ForEach([15, 20, 25, 30, 45, 60], id: \.self) { min in
                            Text("\(min) minutos").tag(min)
                        }
                    }
                    .foregroundStyle(.white)
                }
                .listRowBackground(Color.white.opacity(0.05))

                Section("Notificações") {
                    Toggle("Lembrete de revisão", isOn: $notificationsEnabled)
                        .tint(Color(hex: "#84cc16")!)
                        .foregroundStyle(.white)
                        .onChange(of: notificationsEnabled) { _, enabled in
                            if enabled {
                                Task {
                                    await NotificationService.shared.requestPermission()
                                }
                            }
                        }
                }
                .listRowBackground(Color.white.opacity(0.05))

                Section("Sobre") {
                    HStack {
                        Text("Versão")
                            .foregroundStyle(.white)
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.gray)
                    }

                    HStack {
                        Text("Feito com")
                            .foregroundStyle(.white)
                        Spacer()
                        Text("SwiftUI + SwiftData")
                            .foregroundStyle(.gray)
                    }
                }
                .listRowBackground(Color.white.opacity(0.05))

                Section {
                    Button {
                        appState.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Sair da conta")
                                .foregroundStyle(.red)
                            Spacer()
                        }
                    }
                }
                .listRowBackground(Color.red.opacity(0.1))
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Configurações")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environmentObject(AppState())
}
