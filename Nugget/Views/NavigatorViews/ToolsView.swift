//
//  ToolsView.swift
//  Nugget
//

import SwiftUI

struct ToolsView: View {
    @StateObject var applyHandler = ApplyHandler.shared
    @State private var appear = false

    struct GeneralOption: Identifiable {
        var id = UUID()
        var page: TweakPage
        var view: AnyView
        var title: String
        var imageName: String
        var minVersion: Version = Version(string: "1.0")
        var accentColor: Color = .blue
        var description: String = ""
    }

    struct ToolCategory: Identifiable {
        var id = UUID()
        var title: String
        var icon: String
        var pages: [GeneralOption]
    }

    @State var tools: [ToolCategory] = [
        .init(title: "Sparserestore Tweaks", icon: "wrench.and.screwdriver.fill", pages: [
            .init(page: .MobileGestalt, view: AnyView(GestaltView()),
                  title: NSLocalizedString("Mobile Gestalt", comment: ""),
                  imageName: "platter.filled.top.and.arrow.up.iphone",
                  accentColor: .blue,
                  description: "Device model & subtype spoofing"),
            .init(page: .FeatureFlags, view: AnyView(FeatureFlagsView()),
                  title: NSLocalizedString("Feature Flags", comment: ""),
                  imageName: "flag.fill",
                  minVersion: Version(string: "18.0"),
                  accentColor: .purple,
                  description: "Toggle SpringBoard & Photos flags"),
            .init(page: .Eligibility, view: AnyView(EligibilityView()),
                  title: NSLocalizedString("Eligibility", comment: ""),
                  imageName: "mappin.and.ellipse",
                  minVersion: Version(string: "18.1"),
                  accentColor: .pink,
                  description: "Enable device eligibility features"),
            .init(page: .SpringBoard, view: AnyView(SpringboardTweaksView()),
                  title: NSLocalizedString("SpringBoard", comment: ""),
                  imageName: "apps.iphone",
                  accentColor: .teal,
                  description: "SpringBoard customizations"),
            .init(page: .Internal, view: AnyView(InternalOptionsView()),
                  title: NSLocalizedString("Internal Options", comment: ""),
                  imageName: "internaldrive.fill",
                  accentColor: .orange,
                  description: "System internal settings")
        ]),
        .init(title: "Domain Restore Tweaks", icon: "arrow.clockwise.icloud.fill", pages: [
            .init(page: .StatusBar, view: AnyView(StatusBarView()),
                  title: NSLocalizedString("Status Bar", comment: ""),
                  imageName: "wifi",
                  accentColor: .cyan,
                  description: "Requires Skip Setup")
        ])
    ]

    let userVersion = Version(string: UIDevice.current.systemVersion)

    var body: some View {
        NavigationView {
            ZStack {
                AuroraBackground(colorScheme: .deepSpace)
                StarField()

                FloatingOrb(color: .indigo, size: 280, blurRadius: 90)
                    .offset(x: 80, y: -100)

                ScrollView {
                    VStack(spacing: 24) {
                        ForEach(Array($tools.enumerated()), id: \.element.id) { catIndex, $category in
                            VStack(alignment: .leading, spacing: 12) {
                                // Category header
                                Label(category.title, systemImage: category.icon)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.5))
                                    .textCase(.uppercase)
                                    .tracking(0.8)
                                    .padding(.leading, 4)

                                // Option cards
                                VStack(spacing: 2) {
                                    ForEach(Array($category.pages.enumerated()), id: \.element.id) { pageIndex, $option in
                                        if option.minVersion <= userVersion {
                                            NavigationLink(destination: option.view) {
                                                ToolCard(
                                                    option: option,
                                                    isEnabled: applyHandler.isTweakEnabled(option.page),
                                                    isFirst: pageIndex == 0,
                                                    isLast: pageIndex == category.pages.filter { $0.minVersion <= userVersion }.indices.last ?? 0
                                                )
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                                .background(
                                    ZStack {
                                        MaterialView(.systemThinMaterialDark)
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.04), Color.clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    }
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.8)
                                )
                            }
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(Double(catIndex) * 0.1), value: appear)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "wrench.and.screwdriver.fill")
                            .foregroundStyle(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                        Text("Tools")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .onAppear {
                withAnimation(.easeOut(duration: 0.5)) {
                    appear = true
                }
            }
        }
    }
}

// MARK: - Tool Card

private struct ToolCard: View {
    let option: ToolsView.GeneralOption
    let isEnabled: Bool
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(option.accentColor.opacity(0.18))
                    .frame(width: 44, height: 44)
                Image(systemName: option.imageName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(option.accentColor)
            }

            // Title + description
            VStack(alignment: .leading, spacing: 3) {
                Text(option.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                if !option.description.isEmpty {
                    Text(option.description)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.45))
                }
            }

            Spacer()

            // Enabled badge
            if isEnabled {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .transition(.scale.combined(with: .opacity))
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.25))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !isLast {
                Divider()
                    .background(Color.white.opacity(0.07))
                    .padding(.leading, 74)
            }
        }
    }
}
