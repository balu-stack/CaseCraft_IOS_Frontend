//
//  CaseFormLoadResponse.swift
//  Case
//
//  Created by SAIL L1 on 12/03/26.
//


import Foundation

struct CaseFormLoadResponse: Codable {
    let status: String
    let form: CaseFormDTO?
}

struct CaseFormDTO: Codable {
    let case_id: String

    let chief_complaint: String?
    let presenting_illness: String?
    let past_medical_history: String?
    let medication: String?

    let treatment_suggestions: String?
    let treatment_notes: String?

    let head_shape: String?
    let face_shape: String?
    let arch_shape: String?
    let palatal_vault: String?
}

final class CaseFormLoadAPI {

    static let shared = CaseFormLoadAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func loadForm(caseId: String) async throws -> CaseFormLoadResponse {

        guard let url = URL(string: "\(baseURL)/cases/form/\(caseId)") else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        return try JSONDecoder().decode(CaseFormLoadResponse.self, from: data)
    }
}