//
//  RootView.swift
//  Nugget
//

import SwiftUI

struct RootView: View {
    @State private var selectedTab: Int = 0
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack(alignment: .bottom) {
            // Full-screen content
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                ToolsView()
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            // Custom floating glass tab bar
            FloatingTabBar(selectedTab: $selectedTab)
                .padding(.bottom, 8)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Symbol Effect Compatibility Shim

private struct BounceSymbolEffect: ViewModifier {
    let selected: Bool
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.symbolEffect(.bounce, value: selected)
        } else {
            content.scaleEffect(selected ? 1.15 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: selected)
        }
    }
}

// MARK: - Floating Glass Tab Bar

struct FloatingTabBar: View {
    @Binding var selectedTab: Int

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Home"),
        ("wrench.and.screwdriver.fill", "Tools")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = index
                    }
                } label: {
                    tabItem(icon: tabs[index].icon, label: tabs[index].label, selected: selectedTab == index)
                }
                .buttonStyle(.plain)
                if index < tabs.count - 1 {
                    Divider()
                        .frame(height: 24)
                        .background(Color.white.opacity(0.15))
                }
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 10)
        .background(
            ZStack {
                MaterialView(.systemUltraThinMaterialDark)
                LinearGradient(
                    colors: [Color.white.opacity(0.08), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.25), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 20, x: 0, y: 8)
        .padding(.horizontal, 60)
    }

    @ViewBuilder
    private func tabItem(icon: String, label: String, selected: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: selected ? .semibold : .regular))
                .modifier(BounceSymbolEffect(selected: selected))
                .foregroundStyle(selected
                    ? LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                    : LinearGradient(colors: [.white.opacity(0.5), .white.opacity(0.5)], startPoint: .leading, endPoint: .trailing)
                )
            if selected {
                Text(label)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                    )
                    .transition(.asymmetric(
                        insertion: .push(from: .bottom).combined(with: .opacity),
                        removal: .push(from: .top).combined(with: .opacity)
                    ))
            }
        }
        .padding(.horizontal, selected ? 18 : 14)
        .padding(.vertical, 8)
        .background(
            selected
            ? AnyView(Capsule().fill(Color.white.opacity(0.12)))
            : AnyView(Color.clear)
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
    }
}
