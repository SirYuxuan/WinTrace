//
//  Transaction.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import Foundation
import SwiftData

enum TransactionType: String, Codable, CaseIterable {
    case cash = "现金"
    case wechat = "微信"
    
    var icon: String {
        switch self {
        case .cash: return "dollarsign.circle.fill"
        case .wechat: return "message.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .cash: return "cashGreen"
        case .wechat: return "wechatGreen"
        }
    }
}

@Model
final class Transaction {
    var id: UUID = UUID()
    var amount: Double = 0
    var typeRaw: String = TransactionType.cash.rawValue
    var timestamp: Date = Date()
    var note: String = ""
    var session: GameSession?
    
    var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .cash }
        set { typeRaw = newValue.rawValue }
    }
    
    init(
        amount: Double,
        type: TransactionType,
        note: String = "",
        session: GameSession? = nil
    ) {
        self.id = UUID()
        self.amount = amount
        self.typeRaw = type.rawValue
        self.timestamp = Date()
        self.note = note
        self.session = session
    }
    
    var isWin: Bool {
        amount > 0
    }
    
    var displayAmount: String {
        if amount > 0 {
            return "+\(String(format: "%.0f", amount))"
        } else {
            return String(format: "%.0f", amount)
        }
    }
}
