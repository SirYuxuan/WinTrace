//
//  GameSession.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import Foundation
import SwiftData

@Model
final class GameSession {
    var id: UUID = UUID()
    var startTime: Date = Date()
    var endTime: Date?
    var startingCash: Double = 0
    var startingWeChat: Double = 0
    var isActive: Bool = true
    var note: String = ""
    
    @Relationship(deleteRule: .cascade, inverse: \Transaction.session)
    var transactions: [Transaction]?
    
    init(
        startingCash: Double,
        startingWeChat: Double,
        note: String = ""
    ) {
        self.id = UUID()
        self.startTime = Date()
        self.endTime = nil
        self.startingCash = startingCash
        self.startingWeChat = startingWeChat
        self.isActive = true
        self.note = note
        self.transactions = []
    }
    
    // MARK: - 现金相关计算
    
    var cashTransactions: [Transaction] {
        (transactions ?? []).filter { $0.type == .cash }
    }
    
    var totalCashWin: Double {
        cashTransactions.filter { $0.amount > 0 }.reduce(0) { $0 + $1.amount }
    }
    
    var totalCashLoss: Double {
        cashTransactions.filter { $0.amount < 0 }.reduce(0) { $0 + $1.amount }
    }
    
    var totalCashChange: Double {
        cashTransactions.reduce(0) { $0 + $1.amount }
    }
    
    var currentCash: Double {
        startingCash + totalCashChange
    }
    
    // MARK: - 微信相关计算
    
    var wechatTransactions: [Transaction] {
        (transactions ?? []).filter { $0.type == .wechat }
    }
    
    var totalWeChatWin: Double {
        wechatTransactions.filter { $0.amount > 0 }.reduce(0) { $0 + $1.amount }
    }
    
    var totalWeChatLoss: Double {
        wechatTransactions.filter { $0.amount < 0 }.reduce(0) { $0 + $1.amount }
    }
    
    var totalWeChatChange: Double {
        wechatTransactions.reduce(0) { $0 + $1.amount }
    }
    
    var currentWeChat: Double {
        startingWeChat + totalWeChatChange
    }
    
    // MARK: - 总计
    
    var netResult: Double {
        totalCashChange + totalWeChatChange
    }
    
    var totalWin: Double {
        totalCashWin + totalWeChatWin
    }
    
    var totalLoss: Double {
        totalCashLoss + totalWeChatLoss
    }
    
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    var durationText: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else {
            return "\(minutes)分钟"
        }
    }
    
    func endSession() {
        self.endTime = Date()
        self.isActive = false
    }
}
