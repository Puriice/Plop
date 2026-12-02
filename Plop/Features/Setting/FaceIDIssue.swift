//
//  FaceIDIssue.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//

enum FaceIDIssue {
    case notEnroll, denied, noPasscode, notSupport
    
    var title: String {
        switch self {
        case .notEnroll: "Face ID Not Set Up"
        case .denied: "Face ID Access Off"
        case .noPasscode: "Passcode Required"
        case .notSupport: "Face ID Unavailable"
        }
    }
    
    var message: String {
        switch self {
        case .notEnroll: "Set up Face ID in Settings → Face ID & Passcode, then try again."
        case .denied: "Allow Plop to use Face ID in Settings to lock the app."
        case .noPasscode: "Set a device passcode in Settings to use Face ID lock."
        case .notSupport: "This device doesn't support Face ID."
        }
    }
}
