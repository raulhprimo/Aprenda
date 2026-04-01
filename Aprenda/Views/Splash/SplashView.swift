import SwiftUI

struct SplashView: View {
    @State private var scale = 0.6
    @State private var opacity = 0.0
    @State private var subtitleOpacity = 0.0

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "#84cc16")!, Color(hex: "#22c55e")!],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(scale)

                Text("Aprenda")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .scaleEffect(scale)

                Text("Seu companheiro de estudos")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
                    .opacity(subtitleOpacity)
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeIn(duration: 0.5).delay(0.6)) {
                subtitleOpacity = 1.0
            }
        }
    }
}

#Preview {
    SplashView()
}
