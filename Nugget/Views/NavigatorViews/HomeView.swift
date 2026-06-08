//
//  HomeView.swift
//  Nugget
//

import SwiftUI
import UniformTypeIdentifiers

struct HomeView: View {
    private let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""

    @State var showRevertPage = false
    @State var showPairingFileImporter = false
    @State var showErrorAlert = false
    @State var lastError: String?
    @State var path = NavigationPath()

    // Prefs
    @AppStorage("AutoReboot") var autoReboot: Bool = true
    @AppStorage("PairingFile") var pairingFile: String?
    @AppStorage("SkipSetup") var skipSetup: Bool = true

    @State private var heroAppear = false

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Aurora background
                AuroraBackground(colorScheme: .cosmicBlue)
                StarField()

                // Floating orbs for depth
                VStack {
                    HStack {
                        Spacer()
                        FloatingOrb(color: .purple, size: 260, blurRadius: 80)
                    }
                    Spacer()
                    HStack {
                        FloatingOrb(color: .blue, size: 220, blurRadius: 70)
                        Spacer()
                    }
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // MARK: - Hero Section
                        heroSection
                            .opacity(heroAppear ? 1 : 0)
                            .offset(y: heroAppear ? 0 : 20)

                        // MARK: - Action Cards
                        actionSection
                            .opacity(heroAppear ? 1 : 0)
                            .offset(y: heroAppear ? 0 : 30)

                        // MARK: - Settings Section
                        settingsSection
                            .opacity(heroAppear ? 1 : 0)
                            .offset(y: heroAppear ? 0 : 40)

                        // MARK: - Credits
                        creditsSection
                            .opacity(heroAppear ? 1 : 0)
                            .offset(y: heroAppear ? 0 : 50)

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
                        Image(systemName: "sparkles")
                            .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                        Text("Nugget")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(LinearGradient(colors: [.white, .white.opacity(0.85)], startPoint: .leading, endPoint: .trailing))
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { view in
                if view == "ApplyChanges" {
                    LogView(resetting: false, autoReboot: autoReboot, skipSetup: skipSetup)
                } else if view == "RevertChanges" {
                    LogView(resetting: true, autoReboot: autoReboot, skipSetup: skipSetup)
                }
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK") {}
            } message: {
                Text(lastError ?? "Unknown error")
            }
        }
        .onOpenURL { url in
            if url.pathExtension.lowercased() == "mobiledevicepairing" {
                do {
                    pairingFile = try String(contentsOf: url)
                    startMinimuxer()
                } catch {
                    lastError = error.localizedDescription
                    showErrorAlert.toggle()
                }
            }
        }
        .onAppear {
            _ = start_emotional_damage("127.0.0.1:51820")
            if let altPairingFile = Bundle.main.object(forInfoDictionaryKey: "ALTPairingFile") as? String,
               altPairingFile.count > 5000, pairingFile == nil {
                pairingFile = altPairingFile
            } else if pairingFile == nil,
                      FileManager.default.fileExists(atPath: URL.documents.appendingPathComponent("pairingfile.mobiledevicepairing").path) {
                pairingFile = try? String(contentsOf: URL.documents.appendingPathComponent("pairingfile.mobiledevicepairing"))
            }
            startMinimuxer()

            withAnimation(.easeOut(duration: 0.6)) {
                heroAppear = true
            }
        }
    }

    // MARK: - Hero Section

    @ViewBuilder
    private var heroSection: some View {
        GlassCard(cornerRadius: 28, padding: 24, accentColor: .blue, depth: .shallow) {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 56, height: 56)
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Nugget")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    HStack(spacing: 6) {
                        PillBadge(
                            text: "v\(Bundle.main.releaseVersionNumber ?? "?")",
                            color: .blue
                        )
                        if let buildNum = Int(buildNumber), buildNum != 0 {
                            PillBadge(text: "beta \(buildNumber)", color: .orange)
                        } else {
                            PillBadge(text: "Release", color: .green)
                        }
                    }
                }

                Spacer()

                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(LinearGradient(colors: [.teal, .blue], startPoint: .top, endPoint: .bottom))
            }
        }
        .holographicBorder(cornerRadius: 28)
    }

    // MARK: - Action Section

    @ViewBuilder
    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Actions", systemImage: "hammer.fill")
                .sectionHeaderStyle(color: .white.opacity(0.5))
                .padding(.leading, 4)

            // Apply button — primary
            HStack(spacing: 10) {
                Button {
                    applyChanges(reverting: false)
                } label: {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("Apply Tweaks")
                    }
                }
                .buttonStyle(LiquidGlassButton(accentColor: .blue, fullWidth: true, prominence: .primary))

                Button {
                    UIApplication.shared.alert(
                        title: NSLocalizedString("Info", comment: ""),
                        body: NSLocalizedString("Applies all selected tweaks.", comment: "")
                    )
                } label: {
                    Image(systemName: "info")
                }
                .buttonStyle(LiquidGlassButton(accentColor: .blue, fullWidth: false, prominence: .standard))
            }

            // Remove button
            HStack(spacing: 10) {
                Button {
                    showRevertPage.toggle()
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Remove All Tweaks")
                    }
                }
                .buttonStyle(LiquidGlassButton(accentColor: .red, fullWidth: true, prominence: .destructive))
                .sheet(isPresented: $showRevertPage) {
                    RevertTweaksPopoverView(revertFunction: applyChanges(reverting:))
                }

                Button {
                    UIApplication.shared.alert(
                        title: NSLocalizedString("Info", comment: ""),
                        body: NSLocalizedString("Removes and reverts all tweaks, including mobilegestalt.", comment: "")
                    )
                } label: {
                    Image(systemName: "info")
                }
                .buttonStyle(LiquidGlassButton(accentColor: .red, fullWidth: false, prominence: .destructive))
            }

            // Pairing file
            if !ApplyHandler.shared.trollstore {
                if pairingFile == nil {
                    HStack(spacing: 10) {
                        Button {
                            showPairingFileImporter.toggle()
                        } label: {
                            HStack {
                                Image(systemName: "doc.badge.plus")
                                Text("Select Pairing File")
                            }
                        }
                        .buttonStyle(LiquidGlassButton(accentColor: .green, fullWidth: true, prominence: .standard))
                        .fileImporter(
                            isPresented: $showPairingFileImporter,
                            allowedContentTypes: [
                                UTType(filenameExtension: "mobiledevicepairing", conformingTo: .data)!,
                                UTType(filenameExtension: "mobiledevicepair", conformingTo: .data)!
                            ]
                        ) { result in
                            switch result {
                            case .success(let url):
                                do {
                                    pairingFile = try String(contentsOf: url)
                                    startMinimuxer()
                                } catch {
                                    lastError = error.localizedDescription
                                    showErrorAlert.toggle()
                                }
                            case .failure(let error):
                                lastError = error.localizedDescription
                                showErrorAlert.toggle()
                            }
                        }

                        Button {
                            UIApplication.shared.helpAlert(
                                title: NSLocalizedString("Info", comment: ""),
                                body: NSLocalizedString("Select a pairing file to restore the device. One can be gotten from apps like AltStore or SideStore. Tap \"Help\" for more info.", comment: ""),
                                link: "https://docs.sidestore.io/docs/getting-started/pairing-file"
                            )
                        } label: {
                            Image(systemName: "info")
                        }
                        .buttonStyle(LiquidGlassButton(accentColor: .green, fullWidth: false, prominence: .standard))
                    }
                } else {
                    Button {
                        pairingFile = nil
                    } label: {
                        HStack {
                            Image(systemName: "xmark.circle")
                            Text("Reset Pairing File")
                        }
                    }
                    .buttonStyle(LiquidGlassButton(accentColor: .green, fullWidth: true, prominence: .standard))
                }
            }
        }
    }

    // MARK: - Settings Section

    @ViewBuilder
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Settings", systemImage: "gearshape.fill")
                .sectionHeaderStyle(color: .white.opacity(0.5))
                .padding(.leading, 4)

            GlassCard(cornerRadius: 20, padding: 0, accentColor: .indigo, depth: .medium) {
                VStack(spacing: 0) {
                    settingsRow {
                        Toggle(isOn: $autoReboot) {
                            Label {
                                Text("Auto Reboot After Apply")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white)
                            } icon: {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                            }
                        }
                        .tint(.blue)
                    }

                    Divider().background(Color.white.opacity(0.08))

                    settingsRow {
                        HStack {
                            Label {
                                Text("Traditional Skip Setup")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white)
                            } icon: {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundStyle(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            }
                            Spacer()
                            Button {
                                UIApplication.shared.alert(
                                    title: NSLocalizedString("Info", comment: ""),
                                    body: NSLocalizedString("Applies Cowabunga Lite's Skip Setup method to skip the setup for non-exploit files.\n\nThis may cause issues for some people, so turn it off if you use configuration profiles.\n\nThis will not be applied if you are only applying exploit files.", comment: "")
                                )
                            } label: {
                                Image(systemName: "info.circle")
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                            Toggle("", isOn: $skipSetup)
                                .tint(.purple)
                                .labelsHidden()
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func settingsRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
    }

    // MARK: - Credits Section

    @ViewBuilder
    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Credits", systemImage: "star.fill")
                .sectionHeaderStyle(color: .white.opacity(0.5))
                .padding(.leading, 4)

            GlassCard(cornerRadius: 20, padding: 0, accentColor: .yellow, depth: .medium) {
                VStack(spacing: 0) {
                    let credits: [(imageName: String, url: String, title: String, contribution: String, systemImage: Bool)] = [
                        ("leminlimez", "https://x.com/leminlimez", "leminlimez", NSLocalizedString("Main Developer", comment: ""), false),
                        ("khanhduytran", "https://github.com/khanhduytran0/SparseBox", "khanhduytran0", "SparseBox", false),
                        ("jjtech", "https://github.com/JJTech0130/TrollRestore", "JJTech0130", "Sparserestore", false),
                        ("disfordottie", "https://x.com/disfordottie", "disfordottie", "Some Global Flag Features", false),
                        ("f1shy-dev", "https://gist.github.com/f1shy-dev/23b4a78dc283edd30ae2b2e6429129b5#file-eligibility-plist", "f1shy-dev", "AI Enabler", false),
                        ("app.gift", "https://sidestore.io/", "SideStore", "em_proxy and minimuxer", true),
                        ("cable.connector", "https://libimobiledevice.org", "libimobiledevice", "Restore Library", true)
                    ]

                    ForEach(Array(credits.enumerated()), id: \.offset) { index, credit in
                        LinkCell(
                            imageName: credit.imageName,
                            url: credit.url,
                            title: credit.title,
                            contribution: credit.contribution,
                            systemImage: credit.systemImage,
                            circle: true
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        if index < credits.count - 1 {
                            Divider().background(Color.white.opacity(0.08)).padding(.leading, 56)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    func applyChanges(reverting: Bool) {
        if ApplyHandler.shared.trollstore || ready() {
            if !reverting && ApplyHandler.shared.allEnabledTweaks().isEmpty {
                UIApplication.shared.alert(body: "You do not have any tweaks enabled! Go to the tools page to select some.")
            } else if ApplyHandler.shared.isExploitOnly() {
                path.append(reverting ? "RevertChanges" : "ApplyChanges")
            } else if !ApplyHandler.shared.trollstore {
                UIApplication.shared.confirmAlert(
                    title: "Warning!",
                    body: "You are applying non-exploit related files. This will make the setup screen appear. Click Cancel if you do not wish to proceed.\n\nWhen setting up, you MUST click \"Do not transfer apps & data\".\n\nIf you see a screen that says \"iPhone Partially Set Up\", DO NOT tap the big blue button. You must click \"Continue with Partial Setup\".",
                    onOK: {
                        path.append(reverting ? "RevertChanges" : "ApplyChanges")
                    },
                    noCancel: false
                )
            }
        } else if pairingFile == nil {
            lastError = "Please select your pairing file to continue."
            showErrorAlert.toggle()
        } else {
            lastError = "minimuxer is not ready. Ensure you have WiFi and WireGuard VPN set up."
            showErrorAlert.toggle()
        }
    }

    func startMinimuxer() {
        guard pairingFile != nil else { return }
        target_minimuxer_address()
        do {
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].absoluteString
            try start(pairingFile!, documentsDirectory)
        } catch {
            lastError = error.localizedDescription
            showErrorAlert.toggle()
        }
    }

    // MARK: - Link Cell

    struct LinkCell: View {
        var imageName: String
        var url: String
        var title: String
        var contribution: String
        var systemImage: Bool = false
        var circle: Bool = false

        var body: some View {
            Button {
                if url != "" {
                    UIApplication.shared.open(URL(string: url)!)
                }
            } label: {
                HStack(spacing: 12) {
                    Group {
                        if systemImage {
                            Image(systemName: imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } else if imageName != "" {
                            Image(imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        }
                    }
                    .frame(width: 32, height: 32)
                    .padding(6)
                    .background(Color.blue.opacity(0.15))
                    .clipShape(circle ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: 8)))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                        Text(contribution)
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.5))
                    }

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.3))
                }
            }
            .buttonStyle(.plain)
        }
    }

    init() {
        if let fixMethod = class_getInstanceMethod(UIDocumentPickerViewController.self, Selector(("fix_initForOpeningContentTypes:asCopy:"))),
           let origMethod = class_getInstanceMethod(UIDocumentPickerViewController.self, #selector(UIDocumentPickerViewController.init(forOpeningContentTypes:asCopy:))) {
            method_exchangeImplementations(origMethod, fixMethod)
        }
    }

    public func withArrayOfCStrings<R>(
        _ args: [String],
        _ body: ([UnsafeMutablePointer<CChar>?]) -> R
    ) -> R {
        var cStrings = args.map { strdup($0) }
        cStrings.append(nil)
        defer { cStrings.forEach { free($0) } }
        return body(cStrings)
    }
}
