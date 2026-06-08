//
//  EligibilityView.swift
//  Nugget
//

import SwiftUI

struct EligibilityView: View {
    @StateObject var manager = EligibilityManager.shared

    @State var euEnabler: Bool = false
    @State var aiEnabler: Bool = false
    @State var changeDeviceModel: Bool = false

    var body: some View {
        ZStack {
            AuroraBackground(colorScheme: .cosmicBlue)
                .ignoresSafeArea()

            List {
                // AI Enabler — iOS 18.1+ and iOS 26+
                if #available(iOS 18.1, *) {
                    Section {
                        Toggle(isOn: $aiEnabler) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Enable Apple Intelligence")
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                    Text("Unlocks AI features on unsupported devices")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    showInfoAlert(NSLocalizedString("Enables Apple Intelligence on unsupported devices. It may take a long time to download, be patient and check [Settings] -> General -> iPhone/iPad Storage -> iOS -> Apple Intelligence to see if it is downloading.\n\nIf it doesn't apply, try applying again.", comment: "AI info popup"))
                                } label: {
                                    Image(systemName: "info.circle")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onChange(of: aiEnabler) { nv in
                            manager.toggleAI(nv)
                        }
                        .listRowBackground(Color.white.opacity(0.04))

                        if aiEnabler {
                            Toggle(isOn: $changeDeviceModel) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Spoof Device Model")
                                            .font(.system(size: 15, weight: .medium, design: .rounded))
                                        Text("Spoof to iPhone 16 to download AI models")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button {
                                        showInfoAlert(NSLocalizedString("Spoofs your device model to iPhone 16 (or iPad Pro M4), allowing you to download the AI models.\n\nTurn this on to download the models, then turn this off and reapply after the models are downloading.\n\nNote: While this is on, it breaks Face ID. Reverting the file will fix it.", comment: "Device model changer info popup"))
                                    } label: {
                                        Image(systemName: "info.circle")
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .onChange(of: changeDeviceModel) { nv in
                                manager.setDeviceModelCode(nv)
                            }
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                    } header: {
                        Text("Apple Intelligence")
                            .sectionHeaderStyle()
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .tweakToggle(for: .Eligibility)
        .navigationTitle("Eligibility")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            euEnabler = manager.euEnabler
            aiEnabler = manager.aiEnabler
            changeDeviceModel = manager.spoofingDevice
        }
    }

    func showInfoAlert(_ body: String) {
        UIApplication.shared.alert(title: "Info", body: body)
    }
}
