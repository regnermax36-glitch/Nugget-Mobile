//
//  FeatureFlagsView.swift
//  Nugget
//

import SwiftUI

struct FeatureFlagsView: View {
    @StateObject var ffManager = FeatureFlagManager.shared

    struct FeatureFlagOption: Identifiable {
        var id = UUID()
        var label: String
        var flag: FeatureFlag
        var active: Bool = false
        var minVersion: Version = Version(string: "18.0")
        var description: String = ""
    }

    struct FlagCategory: Identifiable {
        var id = UUID()
        var title: String
        var options: [FeatureFlagOption]
    }

    let userVersion = Version(string: UIDevice.current.systemVersion)

    @State var flagCategories: [FlagCategory] = [
        .init(title: "SpringBoard", options: [
            .init(label: "Lockscreen Clock Animation",
                  flag: .init(id: 0, category: .SpringBoard, flags: ["SwiftUITimeAnimation"]),
                  description: "Enable animated clock on lock screen"),
            .init(label: "Lockscreen Quickswitch & Duplicate Button",
                  flag: .init(id: 1, category: .SpringBoard, flags: ["AutobahnQuickSwitchTransition", "SlipSwitch", "PosterEditorKashida"]),
                  description: "Unlock quick-switch transitions"),
            .init(label: "Apple Intelligence",
                  flag: .init(id: 3, category: .SpringBoard, flags: ["Domino", "SuperDomino"]),
                  description: "Enable Apple Intelligence features"),
            .init(label: "Liquid Glass Effects (iOS 26+)",
                  flag: .init(id: 10, category: .SpringBoard, flags: ["LiquidGlass", "LiquidGlassSystemWide"]),
                  minVersion: Version(string: "26.0"),
                  description: "Full Liquid Glass throughout UI"),
            .init(label: "Dynamic Island Enhancements (iOS 26+)",
                  flag: .init(id: 11, category: .SpringBoard, flags: ["DynamicIslandLiveActivitiesExpanded", "DynamicIslandAlwaysExpanded"]),
                  minVersion: Version(string: "26.0"),
                  description: "Enhanced Dynamic Island behavior"),
            .init(label: "Ambient Display (iOS 26+)",
                  flag: .init(id: 12, category: .SpringBoard, flags: ["AmbientDisplay", "AmbientDisplayAlwaysOn"]),
                  minVersion: Version(string: "26.0"),
                  description: "Always-on ambient display mode"),
        ]),
        .init(title: "Photos", options: [
            .init(label: "Legacy Photo UI",
                  flag: .init(id: 2, category: .Photos, flags: ["Lemonade"], is_list: false, inverted: true),
                  description: "Use old Photos app interface"),
        ])
    ]

    var body: some View {
        ZStack {
            AuroraBackground(colorScheme: .deepSpace)
                .ignoresSafeArea()

            List {
                ForEach($flagCategories) { $category in
                    Section {
                        ForEach($category.options) { $option in
                            if option.minVersion <= userVersion {
                                flagRow(option: $option)
                            }
                        }
                    } header: {
                        Text(category.title)
                            .sectionHeaderStyle()
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .tweakToggle(for: .FeatureFlags)
        .navigationTitle("Feature Flags")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let enabledFlags = ffManager.EnabledFlags
            for (ci, category) in flagCategories.enumerated() {
                for (oi, option) in category.options.enumerated() {
                    for enabledFlag in enabledFlags {
                        if enabledFlag.id == option.flag.id {
                            flagCategories[ci].options[oi].active = true
                            break
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func flagRow(option: Binding<FeatureFlagOption>) -> some View {
        Toggle(isOn: option.active) {
            VStack(alignment: .leading, spacing: 2) {
                Text(option.wrappedValue.label)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                if !option.wrappedValue.description.isEmpty {
                    Text(option.wrappedValue.description)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .onChange(of: option.active.wrappedValue) { nv in
            if nv {
                ffManager.EnabledFlags.append(option.wrappedValue.flag)
            } else {
                ffManager.EnabledFlags.removeAll { $0.id == option.wrappedValue.flag.id }
            }
        }
        .listRowBackground(Color.white.opacity(0.04))
    }
}
