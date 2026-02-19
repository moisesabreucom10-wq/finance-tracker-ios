import SwiftUI
import SwiftData

struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: ExpenseViewModel?
    @State private var showAddExpense = false
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    if vm.expenses.isEmpty {
                        EmptyStateView(
                            icon: "creditcard.trianglebadge.exclamationmark",
                            title: "Sin gastos registrados",
                            message: "Comienza a registrar tus gastos para llevar un control detallado"
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                // Summary Header
                                summaryHeader(vm: vm)
                                
                                // Expenses List
                                LazyVStack(spacing: 12) {
                                    ForEach(vm.filteredExpenses, id: \.self) { expense in
                                        ExpenseCardView(expense: expense, viewModel: vm)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                            }
                        }
                        .searchable(text: $searchText, prompt: "Buscar gastos...")
                        .onChange(of: searchText) { _, newValue in
                            vm.searchText = newValue
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Mis Gastos")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddExpense) {
                if let vm = viewModel {
                    AddExpenseView(viewModel: vm)
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = ExpenseViewModel(modelContext: modelContext)
                }
            }
        }
    }
    
    // MARK: - Summary Header
    @ViewBuilder
    private func summaryHeader(vm: ExpenseViewModel) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                // Total Gastos
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Gastos")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(vm.totalExpenses))
                        .font(.title2.weight(.bold))
                        .foregroundColor(AppColors.expense)
                }
                
                Spacer()
                
                // Restante
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Por Pagar")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(vm.totalRemaining))
                        .font(.title2.weight(.bold))
                        .foregroundColor(AppColors.warning)
                }
            }
            
            // Stats row
            HStack(spacing: 20) {
                StatItem(
                    icon: "doc.text.fill",
                    value: "\(vm.expenses.count)",
                    label: "Total"
                )
                StatItem(
                    icon: "clock.fill",
                    value: "\(vm.activeExpenses.count)",
                    label: "Activos"
                )
                StatItem(
                    icon: "exclamationmark.triangle.fill",
                    value: "\(vm.overdueExpenses.count)",
                    label: "Vencidos",
                    color: vm.overdueExpenses.isEmpty ? AppColors.secondaryText : AppColors.expense
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

// MARK: - Expense Card
struct ExpenseCardView: View {
    let expense: Expense
    let viewModel: ExpenseViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(expense.name)
                        .font(.headline)
                        .foregroundColor(AppColors.primaryText)
                    
                    HStack(spacing: 6) {
                        Image(systemName: expense.paymentMode.icon)
                            .font(.caption2)
                        Text(expense.paymentMode == .cash ? "Contado" : expense.currentInstallmentLabel)
                            .font(.caption)
                    }
                    .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(CurrencyFormatter.format(expense.amount))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.primaryText)
                    
                    if let nextDate = expense.nextPaymentDate {
                        Text(nextDate.formatted())
                            .font(.caption2)
                            .foregroundColor(expense.isOverdue ? AppColors.expense : AppColors.secondaryText)
                    }
                }
            }
            
            if expense.paymentMode == .installments {
                ProgressCardView(
                    title: "",
                    subtitle: expense.frequency.displayName,
                    progress: expense.progress,
                    current: "Pagado: \(CurrencyFormatter.format(expense.paidAmount))",
                    total: "Restante: \(CurrencyFormatter.format(expense.remainingAmount))",
                    accentColor: expense.isFullyPaid ? AppColors.income : AppColors.accent
                )
                
                if !expense.isFullyPaid {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            viewModel.markInstallmentPaid(expense)
                        }
                    } label: {
                        Label("Marcar Cuota Pagada", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle(color: AppColors.income))
                }
            }
        }
        .cardStyle()
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = AppColors.secondaryText
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppColors.primaryText)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }
}
