import Foundation

final class ClinicSession {
    static let shared = ClinicSession()
    private init() {}

    private let clinicIdKey = "CaseCraftClinicId"
    private let clinicNameKey = "CaseCraftClinicName"
    private let clinicEmailKey = "CaseCraftClinicEmail"
    private let clinicPhoneKey = "CaseCraftClinicPhone"

    var clinicId: String {
        get { UserDefaults.standard.string(forKey: clinicIdKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: clinicIdKey) }
    }

    var clinicName: String {
        get { UserDefaults.standard.string(forKey: clinicNameKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: clinicNameKey) }
    }

    var clinicEmail: String {
        get { UserDefaults.standard.string(forKey: clinicEmailKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: clinicEmailKey) }
    }

    var clinicPhone: String {
        get { UserDefaults.standard.string(forKey: clinicPhoneKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: clinicPhoneKey) }
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: clinicIdKey)
        UserDefaults.standard.removeObject(forKey: clinicNameKey)
        UserDefaults.standard.removeObject(forKey: clinicEmailKey)
        UserDefaults.standard.removeObject(forKey: clinicPhoneKey)
    }
}
