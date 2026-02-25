//
//  SettingsView.swift
//  WinTrace
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("iCloudSyncEnabled") private var iCloudEnabled = false
    @State private var showRestartAlert = false
    @State private var pendingValue = false

    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    private let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    var body: some View {
        NavigationStack {
            List {
                // MARK: iCloud
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "icloud.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("iCloud 同步")
                                .font(.body)
                            Text("在所有设备间同步牌局数据")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Toggle("", isOn: Binding(
                            get: { iCloudEnabled },
                            set: { newVal in
                                pendingValue = newVal
                                showRestartAlert = true
                            }
                        ))
                        .labelsHidden()
                    }
                    .padding(.vertical, 4)

                    if iCloudEnabled {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .font(.caption)
                            Text("iCloud 同步已启用，数据将自动同步至 iCloud")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundStyle(.secondary)
                                .font(.caption)
                            Text("关闭时数据仅存储在本机，不跨设备同步")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("数据同步")
                }

                // MARK: 数据
                Section("数据") {
                    NavigationLink {
                        dataInfoView
                    } label: {
                        Label("存储说明", systemImage: "internaldrive")
                    }
                }

                // MARK: 关于
                Section("关于") {
                    HStack {
                        Label("版本", systemImage: "info.circle")
                        Spacer()
                        Text("v\(appVersion) (\(buildNumber))")
                            .foregroundStyle(.secondary)
                    }

                    Link(destination: URL(string: "mailto:support@example.com")!) {
                        Label("反馈问题", systemImage: "envelope")
                    }
                }
            }
            .navigationTitle("设置")
            .alert("需要重启应用", isPresented: $showRestartAlert) {
                Button("取消", role: .cancel) {}
                Button("确认") {
                    iCloudEnabled = pendingValue
                    // 给出提示，用户需手动重启
                }
            } message: {
                Text(pendingValue
                     ? "开启 iCloud 同步后需要重启 App 才能生效。\n\n首次开启会将本地数据迁移到 iCloud。"
                     : "关闭 iCloud 同步后需要重启 App 才能生效。")
            }
        }
    }

    private var dataInfoView: some View {
        List {
            Section("本地存储") {
                Text("牌局记录和交易明细使用 SwiftData 持久化存储在设备本地，即使 App 被杀死也不会丢失。")
                    .font(.subheadline)
            }
            Section("iCloud 同步") {
                Text("开启 iCloud 同步后，数据将通过 CloudKit 同步到你的所有 iPhone/iPad 设备。需要登录同一 Apple ID 才能同步。")
                    .font(.subheadline)
                Text("注意：首次开启同步时，本地已有的历史数据会自动上传到 iCloud。")
                    .font(.subheadline)
            }
            Section("数据安全") {
                Text("所有数据均私密存储在你的个人 iCloud 账户下，开发者无法访问。")
                    .font(.subheadline)
            }
        }
        .navigationTitle("存储说明")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
}
