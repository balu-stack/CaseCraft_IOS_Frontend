import Foundation

final class CaseSession {
    static let shared = CaseSession()
    private init() {}

    var caseId: String = ""
    var patientId: String = ""
}