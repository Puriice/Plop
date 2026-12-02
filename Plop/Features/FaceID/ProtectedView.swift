//
//  ProtectedView.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 2/12/2569 BE.
//

import SwiftUI

struct ProtectedView<Content: View>: View {
    private let content: () -> Content
    @Environment(\.scenePhase) private var scenePhase
    @Environment(SettingService.self) private var settings
    @State private var viewModel = FaceIDViewModel()
    @State private var lockWindow = LockWindow()

    init(content: @escaping () -> Content) {
        self.content = content
    }
    
    private var isLocked: Bool {
        settings.isFaceIDOn && !viewModel.isAuthorized
    }

    var body: some View {
        content()
            .accessibilityHidden(isLocked)
            .onChange(of: isLocked, initial: true) { _, locked in
                if locked {
                    lockWindow.show(LockedView(viewModel: viewModel))
                } else {
                    lockWindow.hide()
                }
            }
            
        .task {
            if settings.isFaceIDOn { viewModel.authenticateIfNeeded() }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard settings.isFaceIDOn else { return }
            
            switch newPhase {
            case .active:
                viewModel.authenticateIfNeeded()
            case .background:
                viewModel.lock()
            default:
                break
            }

        }
        .onChange(of: settings.isFaceIDOn) {
            viewModel.unlock()
        }
    }
}

#Preview("Face ID On") {
    ProtectedView {
        Text("Test")
    }
    .environment(
        SettingService(defaults: .preview([SettingKey.isLockWithFaceID: true]))
    )
}

#Preview("Face ID Off") {
    ProtectedView {
        Text("Test")
    }
    .environment(
        SettingService(defaults: .preview([SettingKey.isLockWithFaceID: false]))
    )
}
