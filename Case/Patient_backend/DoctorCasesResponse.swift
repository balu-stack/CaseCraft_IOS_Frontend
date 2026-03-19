//
//  DoctorCasesResponse.swift
//  Case
//
//  Created by SAIL L1 on 12/03/26.
//


import Foundation

struct DoctorCasesResponse: Codable {
    let status: String
    let cases: [DoctorCaseDTO]
    let message: String?
}

struct DoctorCaseDTO: Codable {
    let case_id: String
    let patient_id: String
    let patient_name: String
    let status: String
    let entry_mode: String
    let date: String
}

final class DoctorCasesAPI {
    static let shared = DoctorCasesAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func fetchCases(doctorId: String) async throws -> DoctorCasesResponse {
        let did = doctorId.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard let url = URL(string: "\(baseURL)/cases/doctor/\(did)") else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"]
            )
        }

        return try JSONDecoder().decode(DoctorCasesResponse.self, from: data)
    }
}