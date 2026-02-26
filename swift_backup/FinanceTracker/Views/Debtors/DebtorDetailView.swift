import SwiftUI

struct DebtorDetailView: View {
    let debtor: Debtor
    let viewModel: DebtorViewModel
    
    @State private var showAddDebtItem = false
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Debtor Header
                debtorHeader
                
                // Debt Items
                if debtor.debtItems.isEmpty {
                    EmptyStateView(
                        icon: "doc.text.magnifyingglass",
                        title: "Sin deudas registradas",
                        message: "Agrega los artículos o préstamos que esta persona te debe"
                    )
                    .frame(height: 250)
                } else {
                    LazyVStack(spacing: 12) {
                        Text("Deudas")
                            .sectionHeaderStyle()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                        
                        ForEach(debtor.debtItems, id: \.self) { item in
                            DebtItemCardView(item: item, viewModel: viewModel)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
        }
        .navigationTitle(debtor.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddDebtItem = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(AppColors.accent)
                }
            }
        }
        .sheet(isPresented: $showAddDebtItem) {
            AddDebtItemView(debtor: debtor, viewModel: viewModel)
        }
    }
    
    // MARK: - Header
    private var debtorHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            Text(debtor.avatarEmoji)
                .font(.system(size: 64))
                .frame(width: 96, height: 96)
                .background(
                    Circle()
                        .fill(AppColors.secondaryBackground)
                        .shadow(color: AppColors.accent.opacity(0.1), radius: 12)
                )
            
            // Name & Status
            VStack(spacing: 6) {
                Text(debtor.name)
                    .font(.title2.weight(.bold))
                    .foregroundColor(AppColors.primaryText)
                
                StatusBadgeView(status: debtor.overallStatus)
            }
            
            // Financial Summary
            HStack(spacing: 0) {
                // Total Debt
                VStack(spacing: 4) {
                    Text("Deuda Total")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(debtor.totalDebt))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.primaryText)
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 36)
                
                // Paid
                VStack(spacing: 4) {
                    Text("Abonado")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(debtor.totalPaid))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.income)
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 36)
                
                // Remaining
                VStack(spacing: 4) {
                    Text("Restante")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(debtor.totalRemaining))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.expense)
                }
                .frame(maxWidth: .infinity)
            }
            
            // Progress
            if debtor.totalDebt > 0 {
                ProgressCardView(
                    title: "Progreso General",
                    subtitle: "\(debtor.debtItems.count) artículo\(debtor.debtItems.count == 1 ? "" : "s")",
                    progress: debtor.progress,
                    current: "Pagado",
                    total: CurrencyFormatter.format(debtor.totalRemaining) + " restante",
                    accentColor: debtor.overallStatus == .paid ? AppColors.income : AppColors.accent
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 12, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

// MARK: - Debt Item Card
struct DebtItemCardView: View {
    let item: DebtItem
    let viewModel: DebtorViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.itemDescription)
                        .font(.headline)
                        .foregroundColor(AppColors.primaryText)
                    
                    Text(item.currentInstallmentLabel)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(CurrencyFormatter.format(item.totalAmount))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.primaryText)
                    
                    StatusBadgeView(status: item.status)
                }
            }
            
            // Progress
            ProgressCardView(
                title: "",
                subtitle: item.frequency.displayName,
                progress: item.progress,
                current: "Pagado: \(CurrencyFormatter.format(item.paidAmount))",
                total: "Restante: \(CurrencyFormatter.format(item.remainingAmount))",
                accentColor: item.isFullyPaid ? AppColors.income : AppColors.warning
            )
            
            // Payment info
            if let nextDate = item.nextPaymentDate {
                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                    Text("Próximo pago: \(nextDate.formatted())")
                        .font(.caption)
                    Spacer()
                    Text("Cuota: \(CurrencyFormatter.format(item.installmentAmount))")
                        .font(.caption.weight(.semibold))
                }
                .foregroundColor(item.isOverdue ? AppColors.expense : AppColors.secondaryText)
                .padding(.top, 2)
            }
            
            // Mark Paid Button
            if !item.isFullyPaid {
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        viewModel.markDebtInstallmentPaid(item)
                    }
                } label: {
                    Label("Registrar Pago", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(SecondaryButtonStyle(color: AppColors.income))
            }
        }
        .cardStyle()
    }
}
