import SwiftUI

final class AppState: ObservableObject {

    enum Screen {
        case splash
        case landing
        case doctorLogin
        case doctorDashboard
        case clinicLogin
        case clinicDashboard
        case clinicRegister
        case clinicForgotPassword
    }

    @Published var screen: Screen = .splash

    @Published var doctorId: String = ""
    @Published var doctorName: String = ""
    @Published var doctorPhone: String = ""
    @Published var specialization: String = ""
}
