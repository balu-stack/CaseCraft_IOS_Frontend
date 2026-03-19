//
//  CaseSession.swift
//  Case
//
//  Created by SAIL L1 on 10/03/26.
//


import Foundation

final class CaseSession {
    static let shared = CaseSession()
    private init() {}

    var caseId: String = ""
    var patientId: String = ""
}