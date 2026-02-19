import Foundation
import SwiftData

@Model
final class Debtor {
    var name: String
    var avatarEmoji: String
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \DebtItem.debtor)
    var debtItems: [DebtItem] = []
    
    init(name: String, avatarEmoji: String = "👤") {
        self.name = name
        self.avatarEmoji = avatarEmoji
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    var totalDebt: Double {
        debtItems.reduce(0) { $0 + $1.totalAmount }
    }
    
    var totalPaid: Double {
        debtItems.reduce(0) { $0 + $1.paidAmount }
    }
    
    var totalRemaining: Double {
        totalDebt - totalPaid
    }
    
    var progress: Double {
        guard totalDebt > 0 else { return 0 }
        return totalPaid / totalDebt
    }
    
    var hasOverdueItems: Bool {
        debtItems.contains { $0.isOverdue }
    }
    
    var activeItemsCount: Int {
        debtItems.filter { !$0.isFullyPaid }.count
    }
    
    var overallStatus: DebtStatus {
        if debtItems.allSatisfy({ $0.isFullyPaid }) && !debtItems.isEmpty {
            return .paid
        } else if totalPaid > 0 {
            return .partiallyPaid
        }
        return .pending
    }
}
