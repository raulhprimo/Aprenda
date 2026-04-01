import Foundation
import SwiftData

@Model
final class PerfilAprendiz {
    @Attribute(.unique) var chave: String
    var valor: String
    var categoria: String

    init(chave: String, valor: String, categoria: String = "identity") {
        self.chave = chave
        self.valor = valor
        self.categoria = categoria
    }
}

// Profile field keys
enum PerfilChave {
    static let nome = "nome"
    static let fotoPerfil = "foto_perfil"
    static let ocupacao = "ocupacao"
    static let formacao = "formacao"
    static let estiloAprendizagem = "estilo_aprendizagem"
    static let ritmo = "ritmo"
    static let dificuldades = "dificuldades"
    static let horasDisponiveis = "horas_disponiveis"
    static let porQueAprender = "por_que_aprender"
    static let principalQueixa = "principal_queixa"
    static let horarioPreferido = "horario_preferido"
    static let objetivoCurto = "objetivo_curto"
    static let objetivoLongo = "objetivo_longo"
}
