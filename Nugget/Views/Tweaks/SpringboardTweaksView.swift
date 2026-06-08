//
//  SpringboardTweaksView.swift
//  Nugget
//

import SwiftUI

struct SpringboardTweaksView: View {
    @StateObject var manager: BasicPlistTweaksManager = BasicPlistTweaksManager.getManager(for: .SpringBoard)!

    var body: some View {
        ZStack {
            AuroraBackground(colorScheme: .auroraGreen)
                .ignoresSafeArea()

            List {
                ForEach($manager.tweaks) { tweak in
                    if tweak.tweakType.wrappedValue == .text {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(tweak.title.wrappedValue)
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                            TextField(tweak.placeholder.wrappedValue, text: tweak.stringValue)
                                .font(.system(size: 14, design: .rounded))
                                .onChange(of: tweak.stringValue.wrappedValue) { nv in
                                    do {
                                        try manager.setTweakValue(tweak.wrappedValue, newVal: nv)
                                    } catch {
                                        UIApplication.shared.alert(body: error.localizedDescription)
                                    }
                                }
                        }
                        .listRowBackground(Color.white.opacity(0.04))
                    } else if tweak.tweakType.wrappedValue == .toggle {
                        Toggle(isOn: tweak.boolValue) {
                            Text(tweak.title.wrappedValue)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                        }
                        .onChange(of: tweak.boolValue.wrappedValue) { nv in
                            do {
                                try manager.setTweakValue(tweak.wrappedValue, newVal: nv)
                            } catch {
                                UIApplication.shared.alert(body: error.localizedDescription)
                            }
                        }
                        .listRowBackground(Color.white.opacity(0.04))
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .tweakToggle(for: .SpringBoard)
        .navigationTitle("SpringBoard Tweaks")
        .navigationBarTitleDisplayMode(.inline)
    }
}
