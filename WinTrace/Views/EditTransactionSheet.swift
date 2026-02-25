//
//  EditTransactionSheet.swift
//  WinTrace
//

import SwiftUI
import SwiftData

struct EditTransactionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var transaction: Transaction

    @State private var amount: String
    @State private var isWin: Bool
    @State private var type: TransactionType
    @State private var timestamp: Date
    @State private var note: String
    @State private var showError = false

    init(transaction: Transaction) {
        self.transaction = transaction
        _amount = State(initialValue: String(format: "%.0f", abs(transaction.amount)))
        _isWin = State(initialValue: transaction.amount > 0)
        _type = State(initialValue: transaction.type)
        _timestamp = State(initialValue: transaction.timestamp)
        _note = State(initialValue: transaction.note)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("交易类型") {
                    Picker("类型", selection: $type) {
                        ForEach(TransactionType.allCases, id: \.self) { t in
                            Label(t.rawValue, systemImage: t.icon).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("输赢", selection: $isWin) {
                        Text("赢 💰").tag(true)
                        Text("输 📉").tag(false)
                    }
                    .pickerStyle(.segmented)
                }

                Section("金额") {
                    TextField("金额", text: $amount)
                        .keyboardType(.decimalPad)
                        .font(.title2)
                }

                Section("时间") {
                    DatePicker("记录时间", selection: $timestamp, displayedComponents: [.date, .hourAndMinute])
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                }

                Section("备注") {
                    TextField("添加备注（可选）", text: $note)
                }
            }
            .navigationTitle("编辑记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(Double(amount) == nil || Double(amount)! <= 0)
                }
            }
            .alert("请输入有效金额", isPresented: $showError) {
                Button("好的") {}
            }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        guard let value = Double(amount), value > 0 else {
            showError = true
            return
        }
        transaction.amount = isWin ? value : -value
        transaction.type = type
        transaction.timestamp = timestamp
        transaction.note = note
        dismiss()
    }
}
