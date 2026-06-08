//
//  TintedButton.swift
//  Nugget
//

import SwiftUI

// Legacy button style — kept for compatibility with tweak sub-views
struct TintedButton: ButtonStyle {
    var color: Color
    var material: UIBlurEffect.Style?
    var fullwidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed

        ZStack {
            if fullwidth {
                configuration.label
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(background)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(color.opacity(0.3), lineWidth: 0.7)
                    )
                    .foregroundStyle(color)
                    .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
            } else {
                configuration.label
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .background(background)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(color.opacity(0.3), lineWidth: 0.7)
                    )
                    .foregroundStyle(color)
                    .shadow(color: color.opacity(0.15), radius: 6, x: 0, y: 3)
            }
        }
        .opacity(pressed ? 0.75 : 1.0)
        .scaleEffect(pressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: pressed)
    }

    @ViewBuilder
    private var background: some View {
        if let mat = material {
            MaterialView(mat)
        } else {
            color.opacity(0.14)
        }
    }

    init(color: Color = .blue, fullwidth: Bool = false) {
        self.color = color
        self.fullwidth = fullwidth
    }

    init(color: Color = .blue, material: UIBlurEffect.Style, fullwidth: Bool = false) {
        self.color = color
        self.material = material
        self.fullwidth = fullwidth
    }
}
