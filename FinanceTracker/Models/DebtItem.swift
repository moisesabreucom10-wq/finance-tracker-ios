import Foundation
import SwiftData

@Model
final class DebtItem {
    var itemDescription: String
    var totalAmount: Double
    var totalInstallments: Int
    var paidInstallments: Int
    var frequencyRaw: String
    var startDate: Date
    var statusRaw: String
    var createdAt: Date
    
    var debtor: Debtor?
    
    init(
        itemDescription: String,
        totalAmount: Double,
        totalInstallments: Int = 1,
        frequency: PaymentFrequency = .monthly,
        startDate: Date = Date()
    ) {
        self.itemDescription = itemDescription
        self.totalAmount = totalAmount
        self.totalInstallments = max(1, totalInstallments)
        self.paidInstallments = 0
        self.frequencyRaw = frequency.rawValue
        self.startDate = startDate
        self.statusRaw = DebtStatus.pending.rawValue
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    var frequency: PaymentFrequency {
        get { PaymentFrequency(rawValue: frequencyRaw) ?? .monthly }
        set { frequencyRaw = newValue.rawValue }
    }
    
    var status: DebtStatus {
        get { DebtStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }
    
    var installmentAmount: Double {
        guard totalInstallments > 0 else { return totalAmount }
        return totalAmount / Double(totalInstallments)
    }
    
    var paidAmount: Double {
        return installmentAmount * Double(paidInstallments)
    }
    
    var remainingAmount: Double {
        return totalAmount - paidAmount
    }
    
    var isFullyPaid: Bool {
        return paidInstallments >= totalInstallments
    }
    
    var progress: Double {
        guard totalInstallments > 0 else { return 0 }
        return Double(paidInstallments) / Double(totalInstallments)
    }
    
    var currentInstallmentLabel: String {
        if isFullyPaid { return "Completado" }
        return "Cuota \(paidInstallments + 1) de \(totalInstallments)"
    }
    
    var nextPaymentDate: Date? {
        guard !isFullyPaid else { return nil }
        return startDate.nextPaymentDate(
            frequency: frequency,
            installmentNumber: paidInstallments
        )
    }
    
    var isOverdue: Bool {
        guard let next = nextPaymentDate else { return false }
        return next.isOverdue
    }
    
    // MARK: - Methods
    
    func markInstallmentPaid() {
        guard !isFullyPaid else { return }
        paidInstallments += 1
        if isFullyPaid {
            status = .paid
        } else {
            status = .partiallyPaid
        }
    }
}
