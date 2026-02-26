import Foundation
import SwiftData
import SwiftUI

@Observable
final class ExpenseViewModel {
    private var modelContext: ModelContext
    
    var expenses: [Expense] = []
    var searchText: String = ""
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchExpenses()
    }
    
    // MARK: - Fetch
    
    func fetchExpenses() {
        let descriptor = FetchDescriptor<Expense>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            expenses = try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching expenses: \(error)")
            expenses = []
        }
    }
    
    // MARK: - CRUD
    
    func addExpense(
        name: String,
        amount: Double,
        paymentMode: PaymentMode,
        totalInstallments: Int,
        frequency: PaymentFrequency,
        startDate: Date
    ) {
        let expense = Expense(
            name: name,
            amount: amount,
            paymentMode: paymentMode,
            totalInstallments: totalInstallments,
            frequency: frequency,
            startDate: startDate
        )
        modelContext.insert(expense)
        saveAndRefresh()
    }
    
    func deleteExpense(_ expense: Expense) {
        modelContext.delete(expense)
        saveAndRefresh()
    }
    
    func deleteExpenses(at offsets: IndexSet) {
        for index in offsets {
            let expense = filteredExpenses[index]
            modelContext.delete(expense)
        }
        saveAndRefresh()
    }
    
    func markInstallmentPaid(_ expense: Expense) {
        guard !expense.isFullyPaid else { return }
        expense.paidInstallments += 1
        saveAndRefresh()
    }
    
    // MARK: - Computed
    
    var filteredExpenses: [Expense] {
        if searchText.isEmpty { return expenses }
        return expenses.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    var totalRemaining: Double {
        expenses.reduce(0) { $0 + $1.remainingAmount }
    }
    
    var activeExpenses: [Expense] {
        expenses.filter { !$0.isFullyPaid }
    }
    
    var overdueExpenses: [Expense] {
        expenses.filter { $0.isOverdue }
    }
    
    // MARK: - Private
    
    private func saveAndRefresh() {
        do {
            try modelContext.save()
        } catch {
            print("Error saving: \(error)")
        }
        fetchExpenses()
    }
}
