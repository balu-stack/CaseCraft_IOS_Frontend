import Foundation

struct SimpleAPIResponse: Codable {
    let status: String
    let message: String
}


final class ClinicDoctorAPI {
    static let shared = ClinicDoctorAPI()
    private init() {}
    
    private let baseURL = "http://127.0.0.1:8000"
    
    func addDoctor(req: AddDoctorRequest) async throws -> AddDoctorResponse {
        guard let url = URL(string: "\(baseURL)/clinic/add-doctor") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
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
        
        return try JSONDecoder().decode(AddDoctorResponse.self, from: data)
    }
    
    // ✅ NEW
    func fetchDoctors(clinicId: String) async throws -> [Doctor] {
        let cid = clinicId.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let encodedId = cid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/clinic/doctors/\(encodedId)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(
                domain: "HTTP",
                code: http.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(body)"]
            )
        }
        
        let res = try JSONDecoder().decode(DoctorsListResponse.self, from: data)
        
        if res.status.lowercased() != "success" {
            throw NSError(
                domain: "API",
                code: 0,
                userInfo: [NSLocalizedDescriptionKey: res.message ?? "Failed to load doctors"]
            )
        }
        
        return res.doctors ?? []
    }
    func deleteDoctor(doctorId: String) async throws -> SimpleAPIResponse {
        let did = doctorId.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let encodedId = did.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)/clinic/doctor/\(encodedId)") else {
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

        return try JSONDecoder().decode(SimpleAPIResponse.self, from: data)
    }
}
