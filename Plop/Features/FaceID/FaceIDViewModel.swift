import LocalAuthentication
//
//  FaceIDViewModel.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 2/12/2569 BE.
//
import SwiftData

@Observable
final class FaceIDViewModel {

    private(set) var isAuthorized = false
    private var isAuthenticating = false
    private var needsAutoPrompt = true
    
    func lock() {
        isAuthorized = false
        needsAutoPrompt = true
    }
    
    func unlock() {
        isAuthorized = true
    }
    
    func authenticateIfNeeded() {
        guard needsAutoPrompt else { return }
        
        needsAutoPrompt = false
        authenticate()
    }

    func authenticate() {
        guard !isAuthorized, !isAuthenticating else { return }
        isAuthenticating = true

        Task {
            defer {
                isAuthenticating = false
            }
            let context = LAContext()
            var error: NSError?

            guard
                context.canEvaluatePolicy(
                    .deviceOwnerAuthentication,
                    error: &error
                )
            else {
                return
            }

            do {
                isAuthorized = try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock Plop to view your data"
                )
            } catch {
                print("Unlock failed:", (error as? LAError)?.code ?? -1)
            }
        }
    }
    
    
}
