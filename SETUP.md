# Aprenda - iOS App Setup

## Pré-requisitos
- macOS Sonoma 14+
- Xcode 15.2+
- iPhone com iOS 17+ (ou Simulador)

## Criar o projeto no Xcode

1. Abra o Xcode
2. **File > New > Project**
3. Escolha **iOS > App**
4. Configure:
   - **Product Name:** Aprenda
   - **Team:** Seu Apple Developer Team
   - **Organization Identifier:** com.seudominio (ex: com.raul)
   - **Interface:** SwiftUI
   - **Storage:** SwiftData
   - **Language:** Swift
5. Salve na pasta `Aprenda/`

## Importar os arquivos

Depois de criar o projeto:

1. No Xcode, delete os arquivos gerados automaticamente:
   - `ContentView.swift` (temos o nosso)
   - `Item.swift` (temos nossos models)
   - `AprendaApp.swift` (temos o nosso)

2. **File > Add Files to "Aprenda"...**
   - Selecione TODAS as pastas dentro de `Aprenda/`:
     - `Models/`
     - `ViewModels/`
     - `Views/`
     - `Services/`
     - `Components/`
     - `Extensions/`
   - E os arquivos raiz:
     - `AprendaApp.swift`
     - `AppState.swift`
     - `RootView.swift`
     - `ContentView.swift`
   - Marque "Copy items if needed"
   - Marque "Create groups"

3. Substitua o `Info.plist` pelo nosso

## Configurar o projeto

### Bundle Identifier
Em **Aprenda > Targets > Aprenda > General**:
- Bundle Identifier: `com.raul.aprenda`
- Deployment Target: iOS 17.0
- Device: iPhone

### Capabilities
Em **Signing & Capabilities**, adicione:
- **Push Notifications**
- **Sign in with Apple**
- **Background Modes** (se quiser Live Activities)

### Aparência
O app já está configurado para dark mode por padrão via Info.plist.

## Build & Run

1. Selecione um simulador iPhone (15 Pro recomendado)
2. `Cmd + R` para build e rodar
3. O app deve abrir com a Splash Screen → Login

## Estrutura do projeto

```
Aprenda/
├── AprendaApp.swift          # Entry point
├── AppState.swift            # Auth state management
├── RootView.swift            # Splash → Auth → Main routing
├── ContentView.swift         # TabView (5 tabs)
├── Models/                   # SwiftData models (13 modelos)
├── ViewModels/               # MVVM view models
├── Views/
│   ├── Splash/              # Splash screen
│   ├── Auth/                # Login (Apple + Email)
│   ├── Onboarding/          # 5-step onboarding
│   ├── Dashboard/           # Home screen
│   ├── Learn/               # Subjects & topics
│   ├── Session/             # Pomodoro study session
│   ├── Review/              # Flashcard review (FSRS)
│   ├── Analytics/           # Charts & stats
│   ├── Diagnostico/         # Self-assessment
│   ├── Mentor/              # AI chat
│   ├── Profile/             # User profile
│   ├── SistemaM/            # 3-pillar system
│   └── Settings/            # App settings
├── Services/
│   ├── FSRSEngine.swift     # Spaced repetition algorithm
│   ├── NotificationService.swift
│   ├── MentorAPIService.swift
│   └── HapticsService.swift
├── Components/              # Reusable UI components
└── Extensions/              # Color+Hex, Date+Helpers
```

## Conectar ao backend

Para o Mentor IA funcionar, configure a URL do backend em
`Services/MentorAPIService.swift`:

```swift
// Em produção, aponte para sua URL Vercel
return "https://seu-app.vercel.app"
```

## Próximos passos

- [ ] Adicionar ícone do app em Assets.xcassets
- [ ] Configurar Supabase Auth (se quiser sync com a versão web)
- [ ] Adicionar Live Activities para o timer Pomodoro
- [ ] Criar widgets para streak e flashcards pendentes
- [ ] Testes unitários para FSRSEngine
- [ ] Submeter para TestFlight
