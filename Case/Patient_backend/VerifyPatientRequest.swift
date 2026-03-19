//
//  VerifyPatientRequest.swift
//  Case
//
//  Created by SAIL L1 on 11/03/26.
//


import Foundation

struct VerifyPatientRequest: Codable {
    let doctor_id: String
    let patient_id: String
}

struct VerifyPatientResponse: Codable {
    let status: String
    let message: String?
    let patient_id: String?
    let patient_name: String?
}

final class VerifyPatientAPI {

    static let shared = VerifyPatientAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func verifyPatient(req: VerifyPatientRequest) async throws -> VerifyPatientResponse {

        guard let url = URL(string: "\(baseURL)/patients/verify") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(req)

        let (data, _) = try await URLSession.shared.data(for: request)

        return try JSONDecoder().decode(VerifyPatientResponse.self, from: data)
    }
}