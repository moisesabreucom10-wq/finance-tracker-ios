import SwiftUI
import SwiftData

struct DebtorsListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DebtorViewModel?
    @State private var showAddDebtor = false
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    if vm.debtors.isEmpty {
                        EmptyStateView(
                            icon: "person.crop.circle.badge.questionmark.fill",
                            title: "Sin morosos",
                            message: "Agrega personas que te deben dinero para llevar un control exacto"
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                // Summary Header
                                summaryHeader(vm: vm)
                                
                                // Debtors List
                                LazyVStack(spacing: 12) {
                                    ForEach(vm.filteredDebtors, id: \.self) { debtor in
                                        NavigationLink(value: debtor) {
                                            DebtorRowView(debtor: debtor)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                            }
                        }
                        .searchable(text: $searchText, prompt: "Buscar morosos...")
                        .onChange(of: searchText) { _, newValue in
                            vm.searchText = newValue
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Morosos")
            .navigationDestination(for: Debtor.self) { debtor in
                if let vm = viewModel {
                    DebtorDetailView(debtor: debtor, viewModel: vm)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddDebtor = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddDebtor) {
                if let vm = viewModel {
                    AddDebtorView(viewModel: vm)
                }
            }
            .onAppear {
                if viewModel == nil {
                    viewModel = DebtorViewModel(modelContext: modelContext)
                }
            }
        }
    }
    
    // MARK: - Summary Header
    @ViewBuilder
    private func summaryHeader(vm: DebtorViewModel) -> some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total por Cobrar")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text(CurrencyFormatter.format(vm.totalOwed))
                        .font(.title.weight(.bold))
                        .foregroundColor(AppColors.expense)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Morosos Activos")
                        .font(.caption.weight(.medium))
                        .foregroundColor(AppColors.secondaryText)
                    Text("\(vm.activeDebtors.count)")
                        .font(.title.weight(.bold))
                        .foregroundColor(AppColors.warning)
                }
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

// MARK: - Debtor Row
struct DebtorRowView: View {
    let debtor: Debtor
    
    var body: some View {
        HStack(spacing: 14) {
            // Avatar
            Text(debtor.avatarEmoji)
                .font(.system(size: 36))
                .frame(width: 52, height: 52)
                .background(
                    Circle()
                        .fill(AppColors.secondaryBackground)
                )
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(debtor.name)
                    .font(.headline)
                    .foregroundColor(AppColors.primaryText)
                
                HStack(spacing: 8) {
                    Text("\(debtor.activeItemsCount) deuda\(debtor.activeItemsCount == 1 ? "" : "s") activa\(debtor.activeItemsCount == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    StatusBadgeView(status: debtor.overallStatus)
                }
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(CurrencyFormatter.format(debtor.totalRemaining))
                    .font(.headline.weight(.bold))
                    .foregroundColor(debtor.totalRemaining > 0 ? AppColors.expense : AppColors.income)
                
                if debtor.totalDebt > 0 {
                    Text("de \(CurrencyFormatter.format(debtor.totalDebt))")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.tertiaryText)
        }
        .cardStyle()
    }
}
