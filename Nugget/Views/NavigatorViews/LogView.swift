//
//  LogView.swift
//  Nugget
//

import SwiftUI

let logPipe = Pipe()

struct LogView: View {
    let resetting: Bool
    let autoReboot: Bool
    let skipSetup: Bool

    @State var log: String = ""
    @State var ran = false

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.08)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Log output area
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(log.isEmpty ? "Waiting for output..." : log)
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(log.isEmpty ? Color.white.opacity(0.3) : Color.green.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(16)

                            Spacer(minLength: 0)
                                .id(0)
                        }
                    }
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.black.opacity(0.5))
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Color.green.opacity(0.2), lineWidth: 0.8)
                        }
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .onAppear {
                        guard !ran else { return }
                        ran = true

                        logPipe.fileHandleForReading.readabilityHandler = { fileHandle in
                            let data = fileHandle.availableData
                            if !data.isEmpty, let logString = String(data: data, encoding: .utf8) {
                                log.append(logString)
                                proxy.scrollTo(0)
                            }
                        }

                        DispatchQueue.global(qos: .background).async {
                            print("APPLYING")
                            if ApplyHandler.shared.trollstore {
                                var succeeded: Bool = false
                                if resetting {
                                    succeeded = ApplyHandler.shared.reset(udid: "", trollstore: true)
                                } else {
                                    succeeded = ApplyHandler.shared.apply(udid: "", skipSetup: false, trollstore: true)
                                }
                                if succeeded {
                                    UIApplication.shared.alert(title: "Success!", body: "Please respring your device to apply changes.")
                                } else {
                                    UIApplication.shared.alert(body: "Please read logs for full error info")
                                }
                                return
                            }

                            let deviceList = MobileDevice.deviceList()
                            guard deviceList.count == 1 else {
                                print("Invalid device count: \(deviceList.count)")
                                return
                            }

                            let udid = deviceList.first!
                            var succeeded: Bool = false
                            if resetting {
                                succeeded = ApplyHandler.shared.reset(udid: udid, trollstore: false)
                            } else {
                                succeeded = ApplyHandler.shared.apply(udid: udid, skipSetup: skipSetup, trollstore: false)
                            }
                            if succeeded && (log.contains("Restore Successful") || log.contains("crash_on_purpose")) {
                                if autoReboot {
                                    print("Rebooting device...")
                                    MobileDevice.rebootDevice(udid: udid)
                                } else {
                                    UIApplication.shared.alert(title: "Success!", body: "Please restart your device to see changes.")
                                }
                            } else if log.contains("Find My") {
                                UIApplication.shared.alert(body: "Find My must be disabled in order to use this tool.\n\nDisable Find My from Settings (Settings -> [Your Name] -> Find My) and then try again.")
                            } else if log.contains("Could not receive from mobilebackup2") {
                                UIApplication.shared.alert(body: "Failed to receive requests from mobilebackup2. Please restart the app and try again.")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Log Output")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    init(resetting: Bool, autoReboot: Bool, skipSetup: Bool) {
        self.resetting = resetting
        self.autoReboot = autoReboot
        self.skipSetup = skipSetup
        setvbuf(stdout, nil, _IOLBF, 0)
        setvbuf(stderr, nil, _IONBF, 0)
        dup2(logPipe.fileHandleForWriting.fileDescriptor, fileno(stdout))
        dup2(logPipe.fileHandleForWriting.fileDescriptor, fileno(stderr))
    }
}
