import Foundation

struct SpeechParseRequest: Codable {
    let transcript: String
}

struct SpeechParseResponse: Codable {
    let chief_complaint: String?
    let presenting_illness: String?
    let past_medical_history: String?
    let medication: String?
}

final class SpeechParserAPI {

    static let shared = SpeechParserAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func parseSpeech(text: String) async throws -> SpeechParseResponse {

        guard let url = URL(string: "\(baseURL)/speech/parse") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = SpeechParseRequest(transcript: text)
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)

        return try JSONDecoder().decode(SpeechParseResponse.self, from: data)
    }
}