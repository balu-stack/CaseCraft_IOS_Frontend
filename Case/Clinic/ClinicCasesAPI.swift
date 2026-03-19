//
//  ClinicCasesAPI.swift
//  Case
//
//  Created by SAIL L1 on 18/03/26.
//


import Foundation

final class ClinicCasesAPI {
    static let shared = ClinicCasesAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func fetchCases(clinicId: String) async throws -> [ClinicCaseItem] {
        let cid = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let encodedId = cid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/clinic/cases/\(encodedId)") else {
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

        let decoded = try JSONDecoder().decode(ClinicCasesListResponse.self, from: data)

        if decoded.status.lowercased() != "success" {
            throw NSError(
                domain: "API",
                code: 0,
                userInfo: [NSLocalizedDescriptionKey: decoded.message ?? "Failed to load cases"]
            )
        }

        return decoded.cases ?? []
    }

    func deleteCase(caseId: String) async throws -> SimpleClinicResponse {
        let cid = caseId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let encodedId = cid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/clinic/case/\(encodedId)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"]
            )
        }

        return try JSONDecoder().decode(SimpleClinicResponse.self, from: data)
    }
}