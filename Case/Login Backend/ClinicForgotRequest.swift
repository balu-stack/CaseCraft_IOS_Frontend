import Foundation

struct ClinicForgotRequest: Codable {
    let clinic_id: String
}

struct ClinicResetRequest: Codable {
    let clinic_id: String
    let otp: String
    let new_password: String
}

final class ClinicForgotAPI {
    static let shared = ClinicForgotAPI()
    private init() {}

    private let baseURL = "http://127.0.0.1:8000"

    func sendOtp(clinicId: String) async throws -> ClinicOtpResponse {
        guard let url = URL(string: "\(baseURL)/clinic/forgot-password/send-otp") else {
            throw URLError(.badURL)
        }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(
            ClinicForgotRequest(clinic_id: clinicId)
        )

        let (data, response) = try await URLSession.shared.data(for: req)

        let raw = String(data: data, encoding: .utf8) ?? ""
        print("Forgot OTP raw response:", raw)

        if let http = response as? HTTPURLResponse {
            print("Forgot OTP status code:", http.statusCode)

            if !(200...299).contains(http.statusCode) {
                throw NSError(
                    domain: "HTTP",
                    code: http.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: raw]
                )
            }
        }

        do {
            return try JSONDecoder().decode(ClinicOtpResponse.self, from: data)
        } catch {
            print("Forgot OTP decode error:", error)
            throw error
        }
    }

    func resetPassword(clinicId: String, otp: String, newPassword: String) async throws -> ClinicOtpResponse {
        guard let url = URL(string: "\(baseURL)/clinic/forgot-password/reset") else {
            throw URLError(.badURL)
        }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(
            ClinicResetRequest(
                clinic_id: clinicId,
                otp: otp,
                new_password: newPassword
            )
        )

        let (data, response) = try await URLSession.shared.data(for: req)

        let raw = String(data: data, encoding: .utf8) ?? ""
        print("Reset password raw response:", raw)

        if let http = response as? HTTPURLResponse {
            print("Reset password status code:", http.statusCode)

            if !(200...299).contains(http.statusCode) {
                throw NSError(
                    domain: "HTTP",
                    code: http.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: raw]
                )
            }
        }

        do {
            return try JSONDecoder().decode(ClinicOtpResponse.self, from: data)
        } catch {
            print("Reset password decode error:", error)
            throw error
        }
    }
}
