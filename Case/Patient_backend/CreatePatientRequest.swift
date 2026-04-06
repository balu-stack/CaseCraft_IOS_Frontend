//
//  CreatePatientRequest.swift
//  Case
//

import Foundation

// MARK: - CREATE PATIENT

struct CreatePatientRequest: Codable {
    let clinic_id: String
    let patient_name: String
    let phone_number: String
    let city: String?
    let state: String?
}

struct CreatePatientResponse: Codable {
    let status: String
    let message: String
    let patient_id: String?
}
// MARK: - PATIENT LIST MODEL

struct ClinicPatient: Identifiable, Codable, Hashable {

    let id: String
    let name: String
    let phone: String
    let city: String
    let state: String

    enum CodingKeys: String, CodingKey {
        case id = "patient_id"
        case name = "patient_name"
        case phone = "phone_number"
        case city
        case state
    }

    init(id: String, name: String, phone: String, city: String, state: String) {
        self.id = id
        self.name = name
        self.phone = phone
        self.city = city
        self.state = state
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        phone = (try? c.decode(String.self, forKey: .phone)) ?? ""
        city = (try? c.decode(String.self, forKey: .city)) ?? ""
        state = (try? c.decode(String.self, forKey: .state)) ?? ""
    }
}

struct FetchPatientsResponse: Codable {
    let status: String
    let message: String?
    let patients: [ClinicPatient]
}

// MARK: - API CLIENT

final class PatientAPI {

    static let shared = PatientAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    // MARK: CREATE PATIENT

    func createPatient(req: CreatePatientRequest) async throws -> CreatePatientResponse {

        guard let url = URL(string: "\(baseURL)/patient/create") else {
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
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP \(http.statusCode): \(body)"
                ]
            )
        }

        return try JSONDecoder().decode(CreatePatientResponse.self, from: data)
    }

    // MARK: FETCH PATIENTS

    func fetchPatients(clinicId: String) async throws -> [ClinicPatient] {

        var comps = URLComponents(string: "\(baseURL)/patient/list")
        comps?.queryItems = [
            URLQueryItem(name: "clinic_id", value: clinicId)
        ]

        guard let url = comps?.url else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {

            let body = String(data: data, encoding: .utf8) ?? ""

            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP \(http.statusCode): \(body)"
                ]
            )
        }

        let res = try JSONDecoder().decode(FetchPatientsResponse.self, from: data)

        if res.status.lowercased() != "success" {
            throw NSError(
                domain: "API",
                code: 0,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        res.message ?? "Failed to load patients"
                ]
            )
        }

        return res.patients
    }

    // MARK: DELETE PATIENT

    func deletePatient(patientId: String) async throws -> SimpleAPIResponse {

        let pid = patientId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let encodedId = pid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/patient/\(encodedId)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {

            let body = String(data: data, encoding: .utf8) ?? ""

            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP \(http.statusCode): \(body)"
                ]
            )
        }

        return try JSONDecoder().decode(SimpleAPIResponse.self, from: data)
    }
}
