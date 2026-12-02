//
//  LockedView.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 3/12/2569 BE.
//

import SwiftUI

struct LockedView: View {
    private let viewModel: FaceIDViewModel

    init(viewModel: FaceIDViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lockStack) {
            HStack(spacing: Theme.Spacing.group) {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.Radius.badge)
                        .fill(Theme.Colors.mint)
                        .frame(
                            width: Theme.Size.lockGlyphIcon,
                            height: Theme.Size.lockGlyphIcon
                        )
                    Image(systemName: "lock")
                        .font(.system(size: Theme.Size.buttonIcon))
                        .foregroundStyle(Theme.Colors.alwaysDeep)
                }
                Text("Plop")
                    .textStyle(.lockWordmark)
            }  // LockGlyphIcon
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.lockGlyph)
                    .fill(Theme.Colors.mintSoft)
                    .frame(
                        width: Theme.Size.lockGlyph,
                        height: Theme.Size.lockGlyph
                    )
                Image(systemName: "faceid")
                    .font(.system(size: Theme.Size.lockGlyphIcon))
                    .foregroundStyle(Theme.Colors.mintDeep)
            }
            VStack(spacing: Theme.Spacing.group) {
                Text("Plop is locked")
                    .textStyle(.lockTitle)
                Text("Your log stays private until you unlock it")
                    .textStyle(.lockSubtitle)
            }
            Spacer()
            Button {
                viewModel.authenticate()
            } label: {
                HStack {
                    Image(systemName: "faceid")
                        .font(.system(size: Theme.Size.buttonIcon))
                    Text("Unlock with Face ID")
                }
            }
            .buttonStyle(.plop(.mint))
            Text("Face ID lock is on • Change it in Settings")
                .textStyle(.lockFooter)
        }
        .padding(.top, Theme.Spacing.lockTop)
        .padding(.horizontal, Theme.Spacing.lockBottom)
        .appBackground()
    }
}

#Preview {
    LockedView(viewModel: FaceIDViewModel())
}
