import SwiftUI

struct StatusBadgeView: View {
    let status: DebtStatus
    
    var body: some View {
        Text(status.displayName)
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .tracking(0.3)
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(color.opacity(0.15))
            )
    }
    
    private var color: Color {
        switch status {
        case .pending: return AppColors.statusPending
        case .partiallyPaid: return AppColors.statusPartial
        case .paid: return AppColors.statusPaid
        }
    }
}
