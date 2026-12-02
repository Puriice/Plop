//
//  LockWindow.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//


import SwiftUI
import UIKit

@MainActor
final class LockWindow {
    private var window: UIWindow?

    func show(_ view: some View) {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState != .unattached })
        else { return }

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.rootViewController = UIHostingController(rootView: view)
        window.makeKeyAndVisible()
        self.window = window
    }

    func hide() {
        guard let window else { return }
        window.isHidden = true
        self.window = nil
        // Give key status back to the app's main window
        window.windowScene?.windows.first { $0 !== window }?.makeKey()
    }
}