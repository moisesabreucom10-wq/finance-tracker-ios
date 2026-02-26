import Foundation
import SwiftData

@Model
final class Expense {
    var name: String
    var amount: Double
    var paymentModeRaw: String
    var totalInstallments: Int
    var paidInstallments: Int
    var frequencyRaw: String
    var startDate: Date
    var createdAt: Date
    
    init(
        name: String,
        amount: Double,
        paymentMode: PaymentMode = .cash,
        totalInstallments: Int = 1,
        frequency: PaymentFrequency = .monthly,
        startDate: Date = Date()
    ) {
        self.name = name
        self.amount = amount
        self.paymentModeRaw = paymentMode.rawValue
        self.totalInstallments = paymentMode == .cash ? 1 : totalInstallments
        self.paidInstallments = 0
        self.frequencyRaw = frequency.rawValue
        self.startDate = startDate
        self.createdAt = Date()
    }
    
    // MARK: - Computed Properties
    
    var paymentMode: PaymentMode {
        get { PaymentMode(rawValue: paymentModeRaw) ?? .cash }
        set { paymentModeRaw = newValue.rawValue }
    }
    
    var frequency: PaymentFrequency {
        get { PaymentFrequency(rawValue: frequencyRaw) ?? .monthly }
        set { frequencyRaw = newValue.rawValue }
    }
    
    var installmentAmount: Double {
        guard totalInstallments > 0 else { return amount }
        return amount / Double(totalInstallments)
    }
    
    var paidAmount: Double {
        return installmentAmount * Double(paidInstallments)
    }
    
    var remainingAmount: Double {
        return amount - paidAmount
    }
    
    var isFullyPaid: Bool {
        return paidInstallments >= totalInstallments
    }
    
    var progress: Double {
        guard totalInstallments > 0 else { return 1.0 }
        return Double(paidInstallments) / Double(totalInstallments)
    }
    
    var currentInstallmentLabel: String {
        if paymentMode == .cash {
            return isFullyPaid ? "Pagado" : "Pendiente"
        }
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
}
