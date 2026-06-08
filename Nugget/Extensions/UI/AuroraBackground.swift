// AuroraBackground.swift — animated aurora/mesh gradient background for iOS 29 vision

import SwiftUI

// MARK: - Aurora Animated Background

struct AuroraBackground: View {
    @State private var animate = false
    var colorScheme: AuroraColorScheme = .cosmicBlue

    enum AuroraColorScheme {
        case cosmicBlue, auroraGreen, solarFlare, deepSpace

        var colors: [[Color]] {
            switch self {
            case .cosmicBlue:
                return [
                    [Color(red: 0.05, green: 0.05, blue: 0.15), Color(red: 0.08, green: 0.12, blue: 0.30)],
                    [Color(red: 0.1, green: 0.2, blue: 0.5).opacity(0.5), Color(red: 0.2, green: 0.1, blue: 0.4).opacity(0.4)],
                    [Color(red: 0.0, green: 0.4, blue: 0.8).opacity(0.3), Color(red: 0.4, green: 0.0, blue: 0.6).opacity(0.25)]
                ]
            case .auroraGreen:
                return [
                    [Color(red: 0.02, green: 0.08, blue: 0.12), Color(red: 0.03, green: 0.12, blue: 0.18)],
                    [Color(red: 0.0, green: 0.5, blue: 0.3).opacity(0.4), Color(red: 0.0, green: 0.3, blue: 0.5).opacity(0.3)],
                    [Color(red: 0.2, green: 0.8, blue: 0.6).opacity(0.2), Color(red: 0.0, green: 0.6, blue: 0.8).opacity(0.2)]
                ]
            case .solarFlare:
                return [
                    [Color(red: 0.1, green: 0.05, blue: 0.05), Color(red: 0.15, green: 0.08, blue: 0.02)],
                    [Color(red: 0.6, green: 0.2, blue: 0.0).opacity(0.35), Color(red: 0.5, green: 0.0, blue: 0.2).opacity(0.3)],
                    [Color(red: 1.0, green: 0.4, blue: 0.0).opacity(0.2), Color(red: 0.8, green: 0.1, blue: 0.3).opacity(0.2)]
                ]
            case .deepSpace:
                return [
                    [Color(red: 0.03, green: 0.03, blue: 0.08), Color(red: 0.05, green: 0.03, blue: 0.12)],
                    [Color(red: 0.15, green: 0.05, blue: 0.35).opacity(0.5), Color(red: 0.05, green: 0.1, blue: 0.3).opacity(0.4)],
                    [Color(red: 0.3, green: 0.0, blue: 0.5).opacity(0.25), Color(red: 0.0, green: 0.2, blue: 0.5).opacity(0.2)]
                ]
            }
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base dark gradient
                LinearGradient(
                    colors: colorScheme.colors[0],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Mid blob layer
                RadialGradient(
                    colors: colorScheme.colors[1],
                    center: animate ? .topTrailing : .bottomLeading,
                    startRadius: 0,
                    endRadius: geo.size.width * 0.85
                )
                .blendMode(.plusLighter)

                // Accent aurora streak
                RadialGradient(
                    colors: colorScheme.colors[2],
                    center: animate ? .bottomLeading : .topTrailing,
                    startRadius: 10,
                    endRadius: geo.size.width * 0.7
                )
                .blendMode(.plusLighter)

                // Star field noise overlay
                Rectangle()
                    .fill(Color.white.opacity(0.015))
                    .blendMode(.overlay)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Floating Orb Accent

struct FloatingOrb: View {
    var color: Color = .blue
    var size: CGFloat = 200
    var blurRadius: CGFloat = 60
    @State private var offset: CGSize = .zero

    var body: some View {
        Circle()
            .fill(color.opacity(0.25))
            .frame(width: size, height: size)
            .blur(radius: blurRadius)
            .offset(offset)
            .onAppear {
                withAnimation(.easeInOut(duration: Double.random(in: 5...9)).repeatForever(autoreverses: true)) {
                    offset = CGSize(
                        width: CGFloat.random(in: -40...40),
                        height: CGFloat.random(in: -40...40)
                    )
                }
            }
    }
}

// MARK: - Stars / Particle Field

struct StarField: View {
    private struct Star: Identifiable {
        let id: Int
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double
        let duration: Double
    }

    private let stars: [Star] = (0..<60).map { i in
        Star(
            id: i,
            x: CGFloat.random(in: 0...1),
            y: CGFloat.random(in: 0...1),
            size: CGFloat.random(in: 0.8...2.2),
            opacity: Double.random(in: 0.2...0.8),
            duration: Double.random(in: 1.5...4.0)
        )
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(stars) { star in
                TwinkleCircle(opacity: star.opacity, duration: star.duration)
                    .frame(width: star.size, height: star.size)
                    .position(
                        x: star.x * geo.size.width,
                        y: star.y * geo.size.height
                    )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

private struct TwinkleCircle: View {
    let opacity: Double
    let duration: Double
    @State private var twinkle = false

    var body: some View {
        Circle()
            .fill(Color.white.opacity(twinkle ? opacity * 0.3 : opacity))
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    twinkle = true
                }
            }
    }
}
