//
//  SaveCaseFormRequest.swift
//  Case
//
//  Created by SAIL L1 on 10/03/26.
//


import Foundation

struct SaveCaseFormRequest: Codable {
    let case_id: String
    let is_final_submit: Bool

    // Page 1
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

    // Page 2
    let treatment_suggestions: String?
    let treatment_notes: String?
    let dental_status: String?

    // Page 3
    let surgical_contraindications: String?
    let teeth_indicated_for_extraction: String?
    let impacted_teeth_war: String?
    let need_for_orthognathic_surgery: String?
    let type_of_orthognathic_corrections: String?
    let growth_or_swelling_present: String?
    let page3_treatment_suggestions: String?
    let page3_notes: String?

    // Page 4
    let missing_teeth: String?
    let edentulousness: String?
    let acp_pdi_classification: String?
    let abutment_adjunct_therapy: String?
    let abutment_inadequate_tooth_structure: String?
    let occlusal_evaluation: String?
    let class_iv_variant: String?
    let sieberts_classification: String?
    let full_mouth_rehab_required: String?

    // Page 5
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

    // Page 6
    let perio_notes: String?
    let perio_chart: String?

    // Page 7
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

struct SimpleCaseFormResponse: Codable {
    let status: String
    let message: String
}

final class CaseFormAPI {
    static let shared = CaseFormAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func saveForm(req: SaveCaseFormRequest) async throws -> SimpleCaseFormResponse {
        guard let url = URL(string: "\(baseURL)/cases/save-form") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(req)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"]
            )
        }

        return try JSONDecoder().decode(SimpleCaseFormResponse.self, from: data)
    }
}
