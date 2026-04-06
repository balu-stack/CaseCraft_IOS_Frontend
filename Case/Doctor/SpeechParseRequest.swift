import Foundation

struct SpeechParseRequest: Codable {
    let transcript: String
}

struct SpeechParseResponse: Codable {
    let chief_complaint: String?
    let presenting_illness: String?
    let past_medical_history: String?
    let medication: String?

    let diet: String?
    let smoking: String?
    let pan_chewing: String?
    let gutkha: String?
    let thumb_chewing: String?
    let tongue_thrusting: String?
    let nail_biting: String?
    let lip_biting: String?
    let mouth_breathing: String?

    let treatment_suggestions: String?
    let treatment_notes: String?

    let surgical_contraindications: String?
    let teeth_indicated_for_extraction: String?
    let impacted_teeth_war: String?
    let need_for_orthognathic_surgery: String?
    let type_of_orthognathic_corrections: String?
    let growth_or_swelling_present: String?
    let page3_treatment_suggestions: String?
    let page3_notes: String?

    let missing_teeth: String?
    let edentulousness: String?
    let acp_pdi_classification: String?
    let abutment_adjunct_therapy: String?
    let abutment_inadequate_tooth_structure: String?
    let occlusal_evaluation: String?
    let class_iv_variant: String?
    let sieberts_classification: String?
    let full_mouth_rehab_required: String?

    let head_shape: String?
    let face_shape: String?
    let arch_shape: String?
    let palatal_vault: String?
    let dental_malocclusion: String?
    let skeletal_malocclusion: String?
    let chin_prominence: String?
    let nasolabial_angle: String?
    let lip_examination: String?
    let maxilla_features: String?
    let mandible_features: String?
    let interarch_relation: String?
    let individual_tooth_variations: String?

    let perio_notes: String?

    let facial_form: String?
    let profile_form: String?
    let salivary_gland: String?
    let tm_joint: String?
    let cervical_lymph_nodes: String?
    let others: String?

    let lip: String?
    let gingiva: String?
    let alveolar_mucosa: String?
    let labial_buccal_mucosa: String?
    let tongue: String?
    let floor_of_mouth: String?
    let palate: String?
    let oro_pharynx: String?

    let labial_frenum_upper: String?
    let labial_frenum_lower: String?
    let buccal_frenum_upper_left: String?
    let buccal_frenum_upper_right: String?
    let buccal_frenum_lower_left: String?
    let buccal_frenum_lower_right: String?
    let lingual_frenum: String?
}

final class SpeechParserAPI {

    static let shared = SpeechParserAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func parseSpeech(text: String) async throws -> SpeechParseResponse {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedText.isEmpty else {
            throw NSError(
                domain: "SpeechParser",
                code: 0,
                userInfo: [NSLocalizedDescriptionKey: "Transcript is empty."]
            )
        }

        guard let url = URL(string: "\(baseURL)/speech/parse") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            SpeechParseRequest(transcript: trimmedText)
        )

        print("Sending transcript to:", url.absoluteString)
        print("Transcript:", trimmedText)

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 300 // 5 minutes
        config.timeoutIntervalForResource = 300
        let session = URLSession(configuration: config)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw NSError(
                domain: "SpeechParser",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Invalid server response."]
            )
        }

        print("Speech parse HTTP status:", http.statusCode)
        if let bodyText = String(data: data, encoding: .utf8) {
            print("Speech parse raw response:", bodyText)
        }

        guard (200...299).contains(http.statusCode) else {
            let bodyText = String(data: data, encoding: .utf8) ?? "No response body"
            throw NSError(
                domain: "SpeechParser",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey: "Server error \(http.statusCode): \(bodyText)"
                ]
            )
        }

        do {
            return try JSONDecoder().decode(SpeechParseResponse.self, from: data)
        } catch {
            let bodyText = String(data: data, encoding: .utf8) ?? "Invalid JSON"
            throw NSError(
                domain: "SpeechParser",
                code: -2,
                userInfo: [
                    NSLocalizedDescriptionKey: "Failed to decode parser response: \(bodyText)"
                ]
            )
        }
    }
}
