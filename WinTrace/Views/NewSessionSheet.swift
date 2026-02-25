//
//  NewSessionSheet.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct NewSessionSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    /// 上一次已结束的牌局（用于带入余额）
    var lastSession: GameSession?
    
    @State private var startingCash: String = ""
    @State private var startingWeChat: String = ""
    @State private var note: String = ""
    @State private var showError = false
    @State private var hasAppliedDefaults = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Image(systemName: "suit.spade.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.blue)
                        Text("开始新牌局")
                            .font(.title2.bold())
                        Text("输入你的初始资金")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .listRowBackground(Color.clear)
                }
                
                // 上次余额提示
                if let last = lastSession {
                    Section {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("上次牌局剩余")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                HStack(spacing: 16) {
                                    Label(String(format: "%.0f", last.currentCash), systemImage: "dollarsign.circle")
                                        .font(.subheadline)
                                        .foregroundStyle(.orange)
                                    Label(String(format: "%.0f", last.currentWeChat), systemImage: "message.circle")
                                        .font(.subheadline)
                                        .foregroundStyle(.green)
                                }
                            }
                            Spacer()
                            Button("使用上次余额") {
                                startingCash = String(format: "%.0f", last.currentCash)
                                startingWeChat = String(format: "%.0f", last.currentWeChat)
                            }
                            .font(.caption)
                            .buttonStyle(.borderedProminent)
                            .tint(.blue)
                        }
                    }
                }
                
                Section("初始资金") {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundStyle(.orange)
                            .font(.title3)
                        TextField("现金金额", text: $startingCash)
                            .keyboardType(.decimalPad)
                            .font(.title3)
                    }
                    
                    HStack {
                        Image(systemName: "message.circle.fill")
                            .foregroundStyle(.green)
                            .font(.title3)
                        TextField("微信金额", text: $startingWeChat)
                            .keyboardType(.decimalPad)
                            .font(.title3)
                    }
                }
                
                Section("备注（可选）") {
                    TextField("例如：周末麻将局", text: $note)
                }
                
                Section {
                    Button {
                        createSession()
                    } label: {
                        HStack {
                            Spacer()
                            Label("开始牌局", systemImage: "play.fill")
                                .font(.headline)
                            Spacer()
                        }
                    }
                    .listRowBackground(Color.blue)
                    .foregroundStyle(.white)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .alert("请输入有效金额", isPresented: $showError) {
                Button("好的") {}
            } message: {
                Text("现金和微信的初始金额不能都为空，且必须为有效数字。")
            }
            .onAppear {
                if !hasAppliedDefaults, let last = lastSession {
                    startingCash = String(format: "%.0f", last.currentCash)
                    startingWeChat = String(format: "%.0f", last.currentWeChat)
                    hasAppliedDefaults = true
                }
            }
        }
    }
    
    private func createSession() {
        let cash = Double(startingCash) ?? 0
        let wechat = Double(startingWeChat) ?? 0
        
        // 至少一个有值
        if startingCash.isEmpty && startingWeChat.isEmpty {
            showError = true
            return
        }
        
        if (!startingCash.isEmpty && Double(startingCash) == nil) ||
           (!startingWeChat.isEmpty && Double(startingWeChat) == nil) {
            showError = true
            return
        }
        
        let session = GameSession(
            startingCash: cash,
            startingWeChat: wechat,
            note: note
        )
        
        modelContext.insert(session)
        dismiss()
    }
}

#Preview {
    NewSessionSheet(lastSession: nil)
        .modelContainer(for: [GameSession.self, Transaction.self], inMemory: true)
}
