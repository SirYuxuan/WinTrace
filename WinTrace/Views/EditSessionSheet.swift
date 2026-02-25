//
//  EditSessionSheet.swift
//  WinTrace
//

import SwiftUI
import SwiftData

struct EditSessionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var session: GameSession

    @State private var note: String
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var startingCash: String
    @State private var startingWeChat: String

    init(session: GameSession) {
        self.session = session
        _note = State(initialValue: session.note)
        _startTime = State(initialValue: session.startTime)
        _endTime = State(initialValue: session.endTime ?? Date())
        _startingCash = State(initialValue: String(format: "%.0f", session.startingCash))
        _startingWeChat = State(initialValue: String(format: "%.0f", session.startingWeChat))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("时间") {
                    DatePicker("开始时间", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                    if session.endTime != nil {
                        DatePicker("结束时间", selection: $endTime, in: startTime..., displayedComponents: [.date, .hourAndMinute])
                            .environment(\.locale, Locale(identifier: "zh_CN"))
                    }
                }

                Section("初始资金") {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundStyle(.orange)
                        TextField("现金初始金额", text: $startingCash)
                            .keyboardType(.decimalPad)
                    }
                    HStack {
                        Image(systemName: "message.circle.fill")
                            .foregroundStyle(.green)
                        TextField("微信初始金额", text: $startingWeChat)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("备注") {
                    TextField("添加备注（可选）", text: $note)
                }
            }
            .navigationTitle("编辑牌局")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                }
            }
        }
    }

    private func save() {
        session.note = note
        session.startTime = startTime
        if session.endTime != nil {
            session.endTime = endTime
        }
        if let cash = Double(startingCash) { session.startingCash = cash }
        if let wechat = Double(startingWeChat) { session.startingWeChat = wechat }
        dismiss()
    }
}
