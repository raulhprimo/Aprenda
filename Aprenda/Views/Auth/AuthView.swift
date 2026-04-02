import SwiftUI
import AuthenticationServices

struct AuthView: View {
    @EnvironmentObject var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        ZStack {
            DS.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 60)

                    // Logo
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#4f46e5")!)
                                .frame(width: 72, height: 72)

                            Image(systemName: "brain.head.profile")
                                .font(.system(size: 34, weight: .medium))
                                .foregroundStyle(.white)
                        }

                        Text("Aprenda")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .tracking(-1)
                            .foregroundStyle(DS.textPrimary)

                        Text(isSignUp ? "Crie sua conta" : "Bem-vindo de volta")
                            .font(.subheadline)
                            .foregroundStyle(DS.textSecondary)
                    }

                    // Sign in with Apple
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        handleAppleSignIn(result)
                    }
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 50)
                    .cornerRadius(DS.radiusLg)
                    .padding(.horizontal, 32)

                    // Divider
                    HStack {
                        Rectangle().frame(height: 1).foregroundStyle(DS.border)
                        Text("ou")
                            .font(.caption)
                            .foregroundStyle(DS.textTertiary)
                        Rectangle().frame(height: 1).foregroundStyle(DS.border)
                    }
                    .padding(.horizontal, 32)

                    // Email + Password
                    VStack(spacing: 14) {
                        TextField("Email", text: $email)
                            .textFieldStyle(.plain)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .padding(14)
                            .background(DS.inputBg)
                            .cornerRadius(DS.radiusLg)
                            .foregroundStyle(DS.textPrimary)

                        SecureField("Senha", text: $password)
                            .textFieldStyle(.plain)
                            .textContentType(isSignUp ? .newPassword : .password)
                            .padding(14)
                            .background(DS.inputBg)
                            .cornerRadius(DS.radiusLg)
                            .foregroundStyle(DS.textPrimary)
                    }
                    .padding(.horizontal, 32)

                    // Submit
                    Button {
                        handleEmailAuth()
                    } label: {
                        HStack {
                            if isLoading {
                                ProgressView().tint(.white)
                            }
                            Text(isSignUp ? "Criar conta" : "Entrar")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(hex: "#4f46e5")!)
                        .foregroundStyle(.white)
                        .cornerRadius(DS.radiusLg)
                    }
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
                    .padding(.horizontal, 32)

                    // Toggle
                    Button {
                        withAnimation { isSignUp.toggle() }
                    } label: {
                        Text(isSignUp ? "Já tem conta? **Entrar**" : "Não tem conta? **Criar**")
                            .font(.subheadline)
                            .foregroundStyle(DS.textSecondary)
                    }

                    Spacer()
                }
            }
        }
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Erro desconhecido")
        }
    }

    private func handleEmailAuth() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            appState.signIn(userId: email, token: "local-token-\(UUID().uuidString)")
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                let userId = credential.user
                appState.signIn(userId: userId, token: "apple-\(userId)")
            }
        case .failure(let error):
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

#Preview {
    AuthView()
        .environmentObject(AppState())
}
