//
//  StartCaseRequest.swift
//  Case
//
//  Created by SAIL L1 on 10/03/26.
//


import Foundation

struct StartCaseRequest: Codable {
    let doctor_id: String
    let patient_id: String
    let entry_mode: String
}

struct StartCaseResponse: Codable {
    let status: String
    let message: String
    let case_id: String?
    let patient_id: String?
    let patient_name: String?
    let case_status: String?
    let is_existing_case: Bool?
}

final class CaseStartAPI {

    static let shared = CaseStartAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func startCase(req: StartCaseRequest) async throws -> StartCaseResponse {

        guard let url = URL(string: "\(baseURL)/cases/start") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(req)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {

            let body = String(data: data, encoding: .utf8) ?? ""

            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"]
            )
        }

        return try JSONDecoder().decode(StartCaseResponse.self, from: data)
    }
}