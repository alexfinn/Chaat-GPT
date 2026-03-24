import Foundation

// MARK: - Request / Response types

private struct ClaudeRequest: Encodable {
    let model: String
    let max_tokens: Int
    let messages: [ClaudeMessage]
}

private struct ClaudeMessage: Encodable {
    let role: String
    let content: String
}

private struct ClaudeResponse: Decodable {
    let content: [ContentBlock]
    struct ContentBlock: Decodable {
        let type: String
        let text: String?
    }
}

// MARK: - Public domain types

struct DishSuggestion: Identifiable {
    var id = UUID()
    let name:                  String
    let description:           String
    let difficulty:            String
    let cookTime:              String
    let availableIngredients:  [String]
    let missingIngredients:    [String]
    let matchPercentage:       Int
}

struct SuggestionResult {
    let dishes: [DishSuggestion]
    let tip:    String
}

// MARK: - Errors

enum ClaudeError: LocalizedError {
    case noAPIKey
    case badResponse(Int)
    case decodingError(String)
    case noContent

    var errorDescription: String? {
        switch self {
        case .noAPIKey:               return "No API key configured. Go to Settings to add your Claude API key."
        case .badResponse(let code):  return "API returned status \(code). Check your API key in Settings."
        case .decodingError(let msg): return "Could not parse response: \(msg)"
        case .noContent:              return "The AI returned an empty response."
        }
    }
}

// MARK: - Service

class ClaudeService {

    static let shared = ClaudeService()
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    private var apiKey: String {
        UserDefaults.standard.string(forKey: "claude_api_key") ?? ""
    }

    // MARK: Suggest dishes from available ingredients

    func suggestDishes(from ingredients: [String]) async throws -> SuggestionResult {
        guard !apiKey.isEmpty else { throw ClaudeError.noAPIKey }

        let list = ingredients.joined(separator: ", ")
        let prompt = """
        I have these Indian cooking ingredients available: \(list)

        Please suggest 5-8 Indian dishes I can make using mostly these ingredients. Be creative and cover a variety of dish types (mains, starters, snacks, etc.).

        Respond ONLY with a valid JSON object — no markdown, no code fences, just the raw JSON:
        {
          "dishes": [
            {
              "name": "Dish Name",
              "description": "1-2 sentence description of the dish",
              "difficulty": "Easy",
              "cookTime": "30 minutes",
              "availableIngredients": ["ingredient1", "ingredient2"],
              "missingIngredients": ["extra1"],
              "matchPercentage": 90
            }
          ],
          "tip": "A single helpful Indian cooking tip based on the available ingredients."
        }
        """

        let body = ClaudeRequest(
            model: "claude-sonnet-4-6",
            max_tokens: 2048,
            messages: [ClaudeMessage(role: "user", content: prompt)]
        )

        var request        = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey,                  forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01",            forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json",      forHTTPHeaderField: "Content-Type")
        request.httpBody   = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw ClaudeError.badResponse(http.statusCode)
        }

        let claude = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        guard let text = claude.content.first?.text, !text.isEmpty else {
            throw ClaudeError.noContent
        }

        return try parseResult(from: text)
    }

    // MARK: Private parsing

    private func parseResult(from text: String) throws -> SuggestionResult {
        // Strip any accidental markdown fences
        let cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```",     with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw ClaudeError.decodingError("Could not encode response as UTF-8")
        }

        guard let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            throw ClaudeError.decodingError("Top-level JSON is not an object")
        }

        let tip = json["tip"] as? String ?? "Enjoy your Indian cooking journey!"

        guard let dishArray = json["dishes"] as? [[String: Any]] else {
            throw ClaudeError.decodingError("Missing 'dishes' array")
        }

        let dishes: [DishSuggestion] = dishArray.compactMap { d in
            guard let name = d["name"] as? String else { return nil }
            return DishSuggestion(
                name:                 name,
                description:          d["description"]           as? String   ?? "",
                difficulty:           d["difficulty"]            as? String   ?? "Medium",
                cookTime:             d["cookTime"]              as? String   ?? "Unknown",
                availableIngredients: d["availableIngredients"]  as? [String] ?? [],
                missingIngredients:   d["missingIngredients"]    as? [String] ?? [],
                matchPercentage:      d["matchPercentage"]       as? Int      ?? 0
            )
        }

        return SuggestionResult(dishes: dishes, tip: tip)
    }
}
