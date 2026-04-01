import Foundation

struct MentorResponse: Codable {
    let text: String
    let actions: [MentorAction]?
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
        // Configure this to point to your Next.js backend
        #if DEBUG
        return "http://localhost:3000"
        #else
        return "https://your-app.vercel.app" // Replace with production URL
        #endif
    }

    private init() {}

    func sendMessage(messages: [MentorMessage]) async throws -> MentorResponse {
        let url = URL(string: "\(baseURL)/api/mentor")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = try JSONEncoder().encode(["messages": messages])
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(MentorResponse.self, from: data)
    }

    func getDailySuggestion() async throws -> String {
        let url = URL(string: "\(baseURL)/api/dashboard/suggestion")!
        let (data, _) = try await URLSession.shared.data(from: url)

        struct SuggestionResponse: Codable {
            let suggestion: String
        }

        let result = try JSONDecoder().decode(SuggestionResponse.self, from: data)
        return result.suggestion
    }

    func generateRoadmap(areaId: String, areaNome: String) async throws {
        let url = URL(string: "\(baseURL)/api/roadmap/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = ["areaId": areaId, "areaNome": areaNome]
        request.httpBody = try JSONEncoder().encode(body)

        let (_, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }
}
