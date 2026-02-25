//
//  WinTraceApp.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

@main
struct WinTraceApp: App {
    // 在 App 启动时根据设置决定是否启用 iCloud
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            GameSession.self,
            Transaction.self
        ])
        
        let iCloudEnabled = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
        
        // 如果启用了 iCloud，尝试创建 CloudKit 容器
        if iCloudEnabled {
            do {
                let config = ModelConfiguration(
                    schema: schema,
                    isStoredInMemoryOnly: false,
                    cloudKitDatabase: .private("iCloud.cc.oofo.WinTrace")
                )
                print("✅ 尝试创建 iCloud 容器...")
                let container = try ModelContainer(for: schema, configurations: [config])
                print("✅ iCloud 容器创建成功")
                return container
            } catch {
                print("⚠️ iCloud 容器创建失败: \(error)")
                print("⚠️ 降级到本地存储")
                // 失败后自动关闭 iCloud 设置
                UserDefaults.standard.set(false, forKey: "iCloudSyncEnabled")
            }
        }
        
        // 创建本地持久化容器（不使用 CloudKit）
        do {
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: .none
            )
            print("✅ 创建本地容器...")
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            print("⚠️ 本地 ModelContainer 创建失败: \(error)")
            
            // 最后尝试内存容器
            do {
                let config = ModelConfiguration(
                    schema: schema,
                    isStoredInMemoryOnly: true,
                    cloudKitDatabase: .none
                )
                return try ModelContainer(for: schema, configurations: [config])
            } catch {
                fatalError("无法创建任何 ModelContainer: \(error)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
