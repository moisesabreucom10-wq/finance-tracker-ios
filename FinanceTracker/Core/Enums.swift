import Foundation

// MARK: - Payment Mode
enum PaymentMode: String, Codable, CaseIterable {
    case cash = "cash"
    case installments = "installments"
    
    var displayName: String {
        switch self {
        case .cash: return "Contado"
        case .installments: return "Cuotas"
        }
    }
    
    var icon: String {
        switch self {
        case .cash: return "banknote.fill"
        case .installments: return "calendar.badge.clock"
        }
    }
}

// MARK: - Payment Frequency
enum PaymentFrequency: String, Codable, CaseIterable {
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"
    
    var displayName: String {
        switch self {
        case .weekly: return "Semanal"
        case .biweekly: return "Quincenal"
        case .monthly: return "Mensual"
        }
    }
    
    var calendarComponent: Calendar.Component {
        switch self {
        case .weekly: return .weekOfYear
        case .biweekly: return .weekOfYear
        case .monthly: return .month
        }
    }
    
    var componentValue: Int {
        switch self {
        case .weekly: return 1
        case .biweekly: return 2
        case .monthly: return 1
        }
    }
}

// MARK: - Debt Status
enum DebtStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case partiallyPaid = "partiallyPaid"
    case paid = "paid"
    
    var displayName: String {
        switch self {
        case .pending: return "Pendiente"
        case .partiallyPaid: return "Parcial"
        case .paid: return "Pagado"
        }
    }
    
    var colorName: String {
        switch self {
        case .pending: return "statusPending"
        case .partiallyPaid: return "statusPartial"
        case .paid: return "statusPaid"
        }
    }
}
