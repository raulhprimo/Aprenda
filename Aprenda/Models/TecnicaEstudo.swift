import SwiftUI

struct TecnicaEstudo: Identifiable, Equatable {
    let id: String
    let emoji: String
    let nome: String
    let tag: String
    let descricao: String
    let passos: [String]
    let cor: Color
    let corBg: Color
    let prompt: String

    static func == (lhs: TecnicaEstudo, rhs: TecnicaEstudo) -> Bool {
        lhs.id == rhs.id
    }
}

extension TecnicaEstudo {
    static let todas: [TecnicaEstudo] = [
        TecnicaEstudo(
            id: "feynman",
            emoji: "💡",
            nome: "Feynman",
            tag: "Compreensão profunda",
            descricao: "Explique um tópico como se fosse para uma criança. A IA avalia e identifica seus gaps de conhecimento.",
            passos: [
                "Ative e diga qual tópico quer explicar",
                "Escreva sua explicação como se falasse com uma criança",
                "A IA avalia e aponta lacunas sem dar respostas",
                "Continue naturalmente — a técnica guia por trás"
            ],
            cor: Color(hex: "#f59e0b")!,
            corBg: Color(hex: "#f59e0b")!.opacity(0.08),
            prompt: "Você é um avaliador socrático. NUNCA explique, NUNCA dê respostas. Apenas faça perguntas sobre lacunas. Máximo 3-4 frases por resposta."
        ),
        TecnicaEstudo(
            id: "quiz",
            emoji: "📝",
            nome: "Quiz Rápido",
            tag: "Teste de conhecimento",
            descricao: "A IA gera perguntas misturando seus assuntos. Teste seu conhecimento real com feedback.",
            passos: [
                "Ative e mencione o que quer testar",
                "A IA gera UMA pergunta de cada vez",
                "Mistura assuntos diferentes quando possível",
                "Após 5 perguntas: nota + pontos fracos"
            ],
            cor: Color(hex: "#6366f1")!,
            corBg: Color(hex: "#6366f1")!.opacity(0.08),
            prompt: "Você é um examinador. Faça UMA pergunta por vez. Corrija, depois próxima. Varie formatos: múltipla escolha, V/F, aberta, preencha."
        ),
        TecnicaEstudo(
            id: "porque",
            emoji: "🤔",
            nome: "Por quê?",
            tag: "Conexões mentais",
            descricao: "Perguntas profundas para forçar conexões entre o que você sabe e o que estudou.",
            passos: [
                "Ative e mencione algo que estudou",
                "A IA faz UMA pergunta 'Por quê?' ou 'Como?'",
                "Cada pergunta vai mais fundo",
                "Se travar, a IA dá dica (não resposta)"
            ],
            cor: Color(hex: "#a855f7")!,
            corBg: Color(hex: "#a855f7")!.opacity(0.08),
            prompt: "Faça perguntas 'Por quê?' e 'Como?'. Não explique. Cada vez mais profundo. Se travar, apenas dê dica."
        ),
        TecnicaEstudo(
            id: "fracos",
            emoji: "🎯",
            nome: "Foco nos Fracos",
            tag: "Prática deliberada",
            descricao: "A IA analisa seus pontos fracos reais e cria exercícios específicos para atacá-los.",
            passos: [
                "Ative — a IA analisa sua memória e dados",
                "Identifica ponto fraco: 'Sua fraqueza parece ser X'",
                "UM exercício específico",
                "Espera sua solução, corrige e aprofunda"
            ],
            cor: Color(hex: "#ef4444")!,
            corBg: Color(hex: "#ef4444")!.opacity(0.08),
            prompt: "Treinador direto e construtivo. Busque memórias e dados para identificar erros. Feedback claro, sem rodeios."
        ),
        TecnicaEstudo(
            id: "reflexao",
            emoji: "🪞",
            nome: "Reflexão",
            tag: "Metacognição",
            descricao: "Pare e reflita: o que está funcionando? O que não? Como ajustar sua estratégia?",
            passos: [
                "Ative e fale sobre como estão os estudos",
                "A IA pergunta: 'O que foi mais difícil?' 'O que faria diferente?'",
                "Identifica padrões: horários, métodos, motivação",
                "Sugere ajustes práticos"
            ],
            cor: Color(hex: "#10b981")!,
            corBg: Color(hex: "#10b981")!.opacity(0.08),
            prompt: "Coach reflexivo focado em PROCESSO, não conteúdo. Uma pergunta reflexiva por vez. Identifique padrões. Empático mas direto."
        ),
        TecnicaEstudo(
            id: "mix",
            emoji: "🔀",
            nome: "Mix Review",
            tag: "Revisão cruzada",
            descricao: "Revisão misturando tópicos de assuntos diferentes para fortalecer conexões.",
            passos: [
                "Ative e diga que quer revisar",
                "A IA alterna entre assuntos DIFERENTES",
                "Após cada resposta: 'Como isso se conecta com [outro]?'",
                "Após 4-5 perguntas: mostra conexões feitas"
            ],
            cor: Color(hex: "#f97316")!,
            corBg: Color(hex: "#f97316")!.opacity(0.08),
            prompt: "Misture assuntos na revisão. Nunca fique em um tema. Alterne perguntas. Mostre conexões. Force interleaving."
        )
    ]
}
