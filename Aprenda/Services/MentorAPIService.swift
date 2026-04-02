import Foundation

struct MentorResponse: Codable {
    let text: String
    let actions: [MentorAction]?
    let type: String?
}

struct MentorAction: Codable, Identifiable {
    var id: String { tipo + "-" + (dados ?? "") }
    let tipo: String
    let label: String
    let dados: String?
}

struct MentorMessage: Codable {
    let role: String
    let content: String
}

class MentorAPIService {
    static let shared = MentorAPIService()

    private var baseURL: String {
        #if DEBUG
        return "http://localhost:3000"
        #else
        return "https://your-app.vercel.app" // Replace with production URL
        #endif
    }

    private init() {}

    func sendMessage(messages: [MentorMessage], tecnicaPrompt: String? = nil) async throws -> MentorResponse {
        let url = URL(string: "\(baseURL)/api/mentor")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60

        var body: [String: Any] = [
            "mensagens": messages.map { ["role": $0.role, "content": $0.content] }
        ]
        if let tecnicaPrompt {
            body["tecnicaPrompt"] = tecnicaPrompt
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        // Parse flexible response
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            let text = json["content"] as? String ?? json["text"] as? String ?? ""
            let type = json["type"] as? String ?? "text"
            return MentorResponse(text: text, actions: nil, type: type)
        }

        return try JSONDecoder().decode(MentorResponse.self, from: data)
    }

    func getDailySuggestion() async throws -> String {
        let url = URL(string: "\(baseURL)/api/dashboard/suggestion")!
        let (data, _) = try await URLSession.shared.data(from: url)

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let suggestion = json["suggestion"] as? String {
            return suggestion
        }
        return ""
    }

    func generateRoadmap(areaId: String, areaNome: String) async throws {
        let url = URL(string: "\(baseURL)/api/roadmap/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        let body: [String: String] = ["areaId": areaId, "areaNome": areaNome]
        request.httpBody = try JSONEncoder().encode(body)

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }

    func checkRoadmapStatus(areaId: String) async throws -> Bool {
        let url = URL(string: "\(baseURL)/api/roadmap/status?areaId=\(areaId)")!
        let (data, _) = try await URLSession.shared.data(from: url)

        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let ready = json["ready"] as? Bool {
            return ready
        }
        return false
    }
}
