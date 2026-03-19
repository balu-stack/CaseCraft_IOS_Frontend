//
//  ClinicAPI.swift
//  Case
//
//  Created by SAIL L1 on 03/03/26.
//

import Foundation

struct ClinicDashboardResponse: Codable {
    let status: String
    let total_doctors: Int
    let total_patients: Int
    let total_cases: Int
    let completed: Int
    let in_progress: Int
    let message: String?
}

final class ClinicAPI {
    static let shared = ClinicAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func registerClinic(req: ClinicRegisterRequest) async throws -> ClinicRegisterResponse {
        guard let url = URL(string: "\(baseURL)/clinic/register") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(req)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            throw NSError(domain: "HTTP", code: http.statusCode)
        }

        return try JSONDecoder().decode(ClinicRegisterResponse.self, from: data)
    }

    func fetchDashboardStats(clinicId: String) async -> ClinicDashboardResponse? {
        let trimmedClinicId = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedClinicId.isEmpty else {
            print("Dashboard error: clinicId is empty")
            return nil
        }

        guard let encodedClinicId = trimmedClinicId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/clinic/dashboard/\(encodedClinicId)") else {
            print("Dashboard error: invalid URL")
            return nil
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let http = response as? HTTPURLResponse else {
                print("Dashboard error: invalid response")
                return nil
            }

            guard (200...299).contains(http.statusCode) else {
                print("Dashboard HTTP error:", http.statusCode)
                if let body = String(data: data, encoding: .utf8) {
                    print("Dashboard response body:", body)
                }
                return nil
            }

            let result = try JSONDecoder().decode(ClinicDashboardResponse.self, from: data)
            return result
        } catch {
            print("Dashboard fetch error:", error)
            return nil
        }
    }
}
