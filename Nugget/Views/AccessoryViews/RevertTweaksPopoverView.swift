//
//  RevertTweaksPopoverView.swift
//  Nugget
//

import SwiftUI

struct RevertTweaksPopoverView: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject var applyHandler = ApplyHandler.shared
    let revertFunction: (_ reverting: Bool) -> Void

    struct TweakOption: Identifiable {
        var id = UUID()
        var page: TweakPage
        var enabled: Bool
    }

    @State var tweakOptions: [TweakOption] = []

    var body: some View {
        NavigationView {
            ZStack {
                AuroraBackground(colorScheme: .solarFlare)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    List {
                        Section {
                            ForEach($tweakOptions) { $option in
                                Toggle(isOn: $option.enabled) {
                                    Text("Revert \(option.page.rawValue)")
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                }
                                .toggleStyle(.switch)
                                .onChange(of: option.enabled) { nv in
                                    if nv {
                                        applyHandler.removingTweaks.insert(option.page)
                                    } else {
                                        applyHandler.removingTweaks.remove(option.page)
                                    }
                                }
                                .listRowBackground(Color.white.opacity(0.04))
                            }
                        } header: {
                            Text("Select Tweaks to Revert").sectionHeaderStyle()
                        }
                    }
                    .scrollContentBackground(.hidden)

                    // Action buttons
                    VStack(spacing: 10) {
                        Button {
                            dismiss()
                            revertFunction(true)
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise.circle.fill")
                                Text("Remove Selected Tweaks")
                            }
                        }
                        .buttonStyle(LiquidGlassButton(accentColor: .red, fullWidth: true, prominence: .destructive))

                        Button {
                            dismiss()
                        } label: {
                            Text("Cancel")
                        }
                        .buttonStyle(LiquidGlassButton(accentColor: .blue, fullWidth: true, prominence: .standard))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        MaterialView(.systemUltraThinMaterialDark)
                    )
                }
            }
            .navigationTitle("Revert Tweaks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .onAppear {
                for page in TweakPage.allCases {
                    tweakOptions.append(.init(page: page, enabled: applyHandler.removingTweaks.contains(page)))
                }
            }
        }
    }
}
