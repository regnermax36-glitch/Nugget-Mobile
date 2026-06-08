// LiquidGlassStyle.swift — futuristic iOS 29-inspired glass UI components

import SwiftUI

// MARK: - Liquid Glass Button Style

struct LiquidGlassButton: ButtonStyle {
    var accentColor: Color = .blue
    var fullWidth: Bool = false
    var prominence: ButtonProminence = .standard

    enum ButtonProminence {
        case standard, primary, destructive, ghost
    }

    func makeBody(configuration: Configuration) -> some View {
        let baseOpacity = configuration.isPressed ? 0.7 : 1.0
        let scaleEffect = configuration.isPressed ? 0.97 : 1.0

        Group {
            if fullWidth {
                configuration.label
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(buttonBackground(isPressed: configuration.isPressed))
                    .foregroundStyle(labelColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(borderGradient, lineWidth: 0.6)
                    )
                    .shadow(color: shadowColor, radius: configuration.isPressed ? 2 : 8, x: 0, y: configuration.isPressed ? 1 : 4)
            } else {
                configuration.label
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 20)
                    .background(buttonBackground(isPressed: configuration.isPressed))
                    .foregroundStyle(labelColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(borderGradient, lineWidth: 0.6)
                    )
                    .shadow(color: shadowColor, radius: configuration.isPressed ? 2 : 6, x: 0, y: configuration.isPressed ? 1 : 3)
            }
        }
        .opacity(baseOpacity)
        .scaleEffect(scaleEffect)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }

    @ViewBuilder
    private func buttonBackground(isPressed: Bool) -> some View {
        switch prominence {
        case .primary:
            ZStack {
                accentColor.opacity(isPressed ? 0.85 : 0.9)
                LinearGradient(
                    colors: [Color.white.opacity(0.25), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        case .destructive:
            ZStack {
                Color.red.opacity(isPressed ? 0.15 : 0.12)
                MaterialView(.systemUltraThinMaterial)
            }
        case .ghost:
            Color.clear
        case .standard:
            ZStack {
                accentColor.opacity(isPressed ? 0.18 : 0.13)
                MaterialView(.systemUltraThinMaterial)
            }
        }
    }

    private var labelColor: Color {
        switch prominence {
        case .primary: return .white
        case .destructive: return .red
        case .ghost: return accentColor
        case .standard: return accentColor
        }
    }

    private var shadowColor: Color {
        switch prominence {
        case .primary: return accentColor.opacity(0.4)
        case .destructive: return Color.red.opacity(0.25)
        default: return accentColor.opacity(0.2)
        }
    }

    private var borderGradient: LinearGradient {
        switch prominence {
        case .primary:
            return LinearGradient(
                colors: [Color.white.opacity(0.4), Color.white.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        default:
            return LinearGradient(
                colors: [accentColor.opacity(0.4), accentColor.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 16
    var accentColor: Color = .blue
    var depth: GlassDepth = .medium

    enum GlassDepth {
        case shallow, medium, deep
        var material: UIBlurEffect.Style {
            switch self {
            case .shallow: return .systemUltraThinMaterial
            case .medium: return .systemThinMaterial
            case .deep: return .systemMaterial
            }
        }
        var borderOpacity: Double {
            switch self {
            case .shallow: return 0.2
            case .medium: return 0.3
            case .deep: return 0.4
            }
        }
    }

    init(cornerRadius: CGFloat = 24, padding: CGFloat = 16, accentColor: Color = .blue, depth: GlassDepth = .medium, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.accentColor = accentColor
        self.depth = depth
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    MaterialView(depth.material)
                    LinearGradient(
                        colors: [accentColor.opacity(0.06), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(depth.borderOpacity),
                                accentColor.opacity(depth.borderOpacity * 0.5),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: accentColor.opacity(0.1), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Pill Badge

struct PillBadge: View {
    let text: String
    var color: Color = .green

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.3), lineWidth: 0.5))
    }
}

// MARK: - Section Header Style

struct SectionHeaderStyle: ViewModifier {
    var color: Color = .secondary

    func body(content: Content) -> some View {
        content
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(color)
            .textCase(.uppercase)
            .tracking(0.8)
    }
}

extension View {
    func sectionHeaderStyle(color: Color = .secondary) -> some View {
        modifier(SectionHeaderStyle(color: color))
    }
}

// MARK: - Gradient Text

struct GradientText: View {
    let text: String
    var font: Font = .title
    var colors: [Color] = [.blue, .purple]

    var body: some View {
        Text(text)
            .font(font)
            .fontWeight(.bold)
            .foregroundStyle(
                LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
            )
    }
}

// MARK: - Holographic Shimmer

struct HolographicBorder: ViewModifier {
    @State private var phase: CGFloat = 0
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content.overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            .blue.opacity(0.6),
                            .purple.opacity(0.6),
                            .pink.opacity(0.5),
                            .teal.opacity(0.6),
                            .blue.opacity(0.6)
                        ]),
                        center: .center,
                        startAngle: .degrees(phase),
                        endAngle: .degrees(phase + 360)
                    ),
                    lineWidth: 1.2
                )
        )
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                phase = 360
            }
        }
    }
}

extension View {
    func holographicBorder(cornerRadius: CGFloat = 24) -> some View {
        modifier(HolographicBorder(cornerRadius: cornerRadius))
    }
}
