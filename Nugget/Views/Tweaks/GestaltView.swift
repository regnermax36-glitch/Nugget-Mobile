//
//  GestaltView.swift
//  Nugget
//

import SwiftUI

struct GestaltView: View {
    let gestaltManager = MobileGestaltManager.shared
    let userVersion = Version(string: UIDevice.current.systemVersion)

    struct GestaltTweak: Identifiable {
        var id = UUID()
        var label: String
        var keys: [String]
        var values: [Any] = [1]
        var active: Bool = false
        var minVersion: Version = Version(string: "1.0")
        var description: String = ""
    }

    struct GestaltSection: Identifiable {
        var id = UUID()
        var title: String = ""
        var tweaks: [GestaltTweak]
    }

    struct DeviceSubType: Identifiable {
        var id = UUID()
        var key: Int
        var title: String
        var minVersion: Version = Version(string: "16.0")
    }

    @State private var CurrentSubType: Int = -1
    @State private var CurrentSubTypeDisplay: String = "Default"

    @State private var modifyResolution: Bool = false
    private let resMode: Int = MobileGestaltManager.shared.getRdarFixMode()
    private let resTitle: String = MobileGestaltManager.shared.getRdarFixTitle()

    @State private var deviceModelChanged: Bool = false
    @State private var deviceModelName: String = ""

    @State var deviceSubTypes: [DeviceSubType] = [
        .init(key: -1, title: NSLocalizedString("Default", comment: "")),
        .init(key: 2436, title: NSLocalizedString("iPhone X Gestures", comment: "")),
        .init(key: 2556, title: NSLocalizedString("iPhone 14 Pro Dynamic Island", comment: "")),
        .init(key: 2796, title: NSLocalizedString("iPhone 14 Pro Max Dynamic Island", comment: "")),
        .init(key: 2976, title: NSLocalizedString("iPhone 15 Pro Max Dynamic Island", comment: ""), minVersion: Version(string: "17.0")),
        .init(key: 2622, title: NSLocalizedString("iPhone 16 Pro Dynamic Island", comment: ""), minVersion: Version(string: "18.0")),
        .init(key: 2868, title: NSLocalizedString("iPhone 16 Pro Max Dynamic Island", comment: ""), minVersion: Version(string: "18.0")),
        .init(key: 3066, title: NSLocalizedString("iPhone 17 Pro Dynamic Island", comment: ""), minVersion: Version(string: "26.0")),
        .init(key: 3120, title: NSLocalizedString("iPhone 17 Pro Max Dynamic Island", comment: ""), minVersion: Version(string: "26.0"))
    ]

    @State var gestaltSections: [GestaltSection] = [
        .init(title: "Device Features", tweaks: [
            .init(label: "Enable Boot Chime", keys: ["QHxt+hGLaBPbQJbXiUJX3w"]),
            .init(label: "Enable Charge Limit", keys: ["37NVydb//GP/GrhuTN+exg"]),
            .init(label: "Enable Collision SOS", keys: ["HCzWusHQwZDea6nNhaKndw"]),
            .init(label: "Enable Tap to Wake (iPhone SE)", keys: ["yZf3GTRMGTuwSV/lD7Cagw"]),
            .init(label: "Enable iPhone 16 Camera Button Settings", keys: ["CwvKxM2cEogD3p+HYgaW0Q", "oOV1jhJbdV3AddkcCg0AEA"], values: [1, 1], minVersion: Version(string: "18.0")),
            .init(label: "Disable Wallpaper Parallax", keys: ["UIParallaxCapability"], values: [0])
        ]),
        .init(title: "Multitasking & Display", tweaks: [
            .init(label: "Enable Stage Manager (WARNING: risky on some devices)", keys: ["qeaj75wk3HF4DwQ8qbIi7g"], values: [1]),
            .init(label: "Enable iPad Multitasking (WARNING: may be risky on phones)", keys: ["mG0AnH/Vy1veoqoLRAIgTA", "UCG5MkVahJxG1YULbbd5Bg", "ZYqko/XM5zD3XBfN5RmaXA", "nVh/gwNpy7Jv1NOk00CMrw", "uKc7FPnEO++lVhHWHFlGbQ"], values: [1, 1, 1, 1, 1]),
            .init(label: "Allow iPad Apps on iPhone", keys: ["9MZ5AdH43csAUajl/dU+IQ"], values: [[1, 2]]),
            .init(label: "Disable Region Restrictions (Shutter Sound etc.)", keys: ["h63QSdBCiT/z0WU6rdQv6Q", "zHeENZu+wbg7PUprwNwBWg"], values: ["US", "LL/A"]),
            .init(label: "Enable Apple Pencil", keys: ["yhHcB0iH0d1XzPO/CFd3ow"]),
            .init(label: "Toggle Action Button", keys: ["cT44WE1EohiwRzhsZ8xEsw"])
        ]),
        .init(title: "System & Advanced", tweaks: [
            .init(label: "Toggle Internal Storage (WARNING: risky for iPads)", keys: ["LBJfwOEzExRxzlAnSuI7eg"]),
            .init(label: "Set as Apple Internal Install (Metal HUD in any app)", keys: ["EqrsVvjcYDdxHBiQmGhAWw"]),
            .init(label: "Always On Display", keys: ["2OOJf1VhaM7NxfRok3HbWQ", "j8/Omm6s1lsmTDFsXjsBfA"], values: [1, 1], minVersion: Version(string: "18.0")),
            .init(label: "Enable Crash Reporter", keys: ["iELBvbQCab0Kd5vxEnBbkQ"], values: [1], minVersion: Version(string: "26.0"),
                  description: "iOS 26+ crash diagnostics"),
            .init(label: "Enable Neural Engine Diagnostics", keys: ["nEMkPbUodOH1h3b1VKf2Bg"], values: [1], minVersion: Version(string: "26.0"),
                  description: "iOS 26+ AI diagnostic mode")
        ])
    ]

    var body: some View {
        ZStack {
            AuroraBackground(colorScheme: .deepSpace)
                .ignoresSafeArea()

            List {
                // Device Identity Section
                Section {
                    // Gestures / Dynamic Island
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.blue.opacity(0.18))
                                .frame(width: 36, height: 36)
                            Image(systemName: "iphone.gen3")
                                .font(.system(size: 16))
                                .foregroundStyle(.blue)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Gestures / Dynamic Island")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                            Text(CurrentSubTypeDisplay)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            showSubTypeChangerPopup()
                        } label: {
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.blue)
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.04))

                    // Resolution fix
                    if resMode > 0 {
                        Toggle(isOn: $modifyResolution) {
                            Text("\(resTitle) (modifies resolution)")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                        }
                        .onChange(of: modifyResolution) { nv in
                            gestaltManager.setGestaltValue(key: "IOMobileGraphicsFamily", value: nv ? resMode : 0)
                        }
                        .listRowBackground(Color.white.opacity(0.04))
                    }

                    // Device model name
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle(isOn: $deviceModelChanged) {
                            Text("Change Device Model Name")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                        }
                        .onChange(of: deviceModelChanged) { nv in
                            if nv, deviceModelName != "" {
                                gestaltManager.setGestaltValue(key: "ArtworkDeviceProductDescription", value: deviceModelName)
                            } else {
                                gestaltManager.removeGestaltValue(key: "ArtworkDeviceProductDescription")
                            }
                        }
                        if deviceModelChanged {
                            TextField("Device Model Name", text: $deviceModelName)
                                .font(.system(size: 14, design: .rounded))
                                .onChange(of: deviceModelName) { nv in
                                    if deviceModelChanged {
                                        gestaltManager.setGestaltValue(key: "ArtworkDeviceProductDescription", value: nv)
                                    }
                                }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.04))
                } header: {
                    Text("Device Identity").sectionHeaderStyle()
                }

                // Tweak sections
                ForEach($gestaltSections) { $section in
                    let visibleTweaks = section.tweaks.filter { userVersion >= $0.minVersion }
                    if !visibleTweaks.isEmpty {
                        Section {
                            ForEach($section.tweaks) { $tweak in
                                if userVersion >= tweak.minVersion {
                                    Toggle(isOn: $tweak.active) {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(tweak.label)
                                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                            if !tweak.description.isEmpty {
                                                Text(tweak.description)
                                                    .font(.system(size: 12))
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                    .onChange(of: tweak.active) { nv in
                                        if nv {
                                            gestaltManager.setGestaltValues(keys: tweak.keys, values: tweak.values)
                                        } else {
                                            gestaltManager.removeGestaltValues(keys: tweak.keys)
                                        }
                                    }
                                    .listRowBackground(Color.white.opacity(0.04))
                                }
                            }
                        } header: {
                            Text(section.title).sectionHeaderStyle()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .tweakToggle(for: .MobileGestalt)
        .navigationTitle("Mobile Gestalt")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            for (i, deviceSubType) in deviceSubTypes.enumerated() {
                if deviceSubType.key == -1 {
                    deviceSubTypes[i].key = gestaltManager.deviceSubType
                    break
                }
            }
            let enabledTweaks = gestaltManager.getEnabledTweaks()
            if let subtype = enabledTweaks["ArtworkDeviceSubType"] as? Int {
                CurrentSubType = subtype
                for deviceSubType in deviceSubTypes {
                    if deviceSubType.key == subtype {
                        CurrentSubTypeDisplay = deviceSubType.title
                        break
                    }
                }
            }
            if let resChange = enabledTweaks["IOMobileGraphicsFamily"] as? Bool {
                modifyResolution = resChange
            }
            if let modelName = enabledTweaks["ArtworkDeviceProductDescription"] as? String {
                deviceModelName = modelName
                deviceModelChanged = true
            }
            for (i, section) in gestaltSections.enumerated() {
                for (j, tweak) in section.tweaks.enumerated() {
                    if tweak.keys.count > 0 && enabledTweaks[tweak.keys[0]] != nil {
                        gestaltSections[i].tweaks[j].active = true
                    }
                }
            }
        }
    }

    func showSubTypeChangerPopup() {
        let alert = UIAlertController(title: NSLocalizedString("Choose a device subtype", comment: ""), message: "", preferredStyle: .actionSheet)

        for type in deviceSubTypes {
            if userVersion >= type.minVersion {
                let newAction = UIAlertAction(title: type.title + " (" + String(type.key) + ")", style: .default) { _ in
                    gestaltManager.setGestaltValue(key: "ArtworkDeviceSubType", value: type.key)
                    CurrentSubType = type.key
                    CurrentSubTypeDisplay = type.title
                }
                if CurrentSubType == type.key {
                    newAction.setValue(true, forKey: "checked")
                }
                alert.addAction(newAction)
            }
        }

        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel))

        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let rootVC = scene?.windows.first?.rootViewController
        let view: UIView = rootVC!.view
        alert.popoverPresentationController?.sourceView = view
        alert.popoverPresentationController?.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.maxY, width: 0, height: 0)
        rootVC?.present(alert, animated: true)
    }
}
