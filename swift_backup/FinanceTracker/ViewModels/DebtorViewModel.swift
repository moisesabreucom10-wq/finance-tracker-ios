import Foundation
import SwiftData
import SwiftUI

@Observable
final class DebtorViewModel {
    private var modelContext: ModelContext
    
    var debtors: [Debtor] = []
    var searchText: String = ""
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchDebtors()
    }
    
    // MARK: - Fetch
    
    func fetchDebtors() {
        let descriptor = FetchDescriptor<Debtor>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            debtors = try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching debtors: \(error)")
            debtors = []
        }
    }
    
    // MARK: - Debtor CRUD
    
    func addDebtor(name: String, emoji: String) {
        let debtor = Debtor(name: name, avatarEmoji: emoji)
        modelContext.insert(debtor)
        saveAndRefresh()
    }
    
    func deleteDebtor(_ debtor: Debtor) {
        modelContext.delete(debtor)
        saveAndRefresh()
    }
    
    func deleteDebtors(at offsets: IndexSet) {
        for index in offsets {
            let debtor = filteredDebtors[index]
            modelContext.delete(debtor)
        }
        saveAndRefresh()
    }
    
    // MARK: - DebtItem CRUD
    
    func addDebtItem(
        to debtor: Debtor,
        description: String,
        totalAmount: Double,
        totalInstallments: Int,
        frequency: PaymentFrequency,
        startDate: Date
    ) {
        let item = DebtItem(
            itemDescription: description,
            totalAmount: totalAmount,
            totalInstallments: totalInstallments,
            frequency: frequency,
            startDate: startDate
        )
        item.debtor = debtor
        debtor.debtItems.append(item)
        modelContext.insert(item)
        saveAndRefresh()
    }
    
    func deleteDebtItem(_ item: DebtItem) {
        modelContext.delete(item)
        saveAndRefresh()
    }
    
    func markDebtInstallmentPaid(_ item: DebtItem) {
        item.markInstallmentPaid()
        saveAndRefresh()
    }
    
    // MARK: - Computed
    
    var filteredDebtors: [Debtor] {
        if searchText.isEmpty { return debtors }
        return debtors.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var totalOwed: Double {
        debtors.reduce(0) { $0 + $1.totalRemaining }
    }
    
    var totalDebtors: Int {
        debtors.count
    }
    
    var activeDebtors: [Debtor] {
        debtors.filter { $0.totalRemaining > 0 }
    }
    
    // MARK: - Private
    
    private func saveAndRefresh() {
        do {
            try modelContext.save()
        } catch {
            print("Error saving: \(error)")
        }
        fetchDebtors()
    }
}
