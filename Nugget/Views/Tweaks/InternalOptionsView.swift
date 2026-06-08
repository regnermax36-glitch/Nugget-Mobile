//
//  InternalOptionsView.swift
//  Nugget
//

import SwiftUI

struct InternalOptionsView: View {
    @StateObject var manager: BasicPlistTweaksManager = BasicPlistTweaksManager.getManager(for: .Internal)!

    var body: some View {
        ZStack {
            AuroraBackground(colorScheme: .solarFlare)
                .ignoresSafeArea()

            List {
                ForEach($manager.tweaks) { tweak in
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
            .scrollContentBackground(.hidden)
        }
        .tweakToggle(for: .Internal)
        .navigationTitle("Internal Options")
        .navigationBarTitleDisplayMode(.inline)
    }
}
