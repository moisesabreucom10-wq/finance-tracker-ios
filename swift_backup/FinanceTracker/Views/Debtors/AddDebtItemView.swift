import SwiftUI

struct AddDebtItemView: View {
    @Environment(\.dismiss) private var dismiss
    let debtor: Debtor
    let viewModel: DebtorViewModel
    
    @State private var itemDescription = ""
    @State private var amount: Double = 0
    @State private var paymentMode: PaymentMode = .installments
    @State private var installments: Int = 2
    @State private var frequency: PaymentFrequency = .monthly
    @State private var startDate = Date()
    
    private var isValid: Bool {
        !itemDescription.trimmingCharacters(in: .whitespaces).isEmpty && amount > 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Debtor Info
                    HStack(spacing: 12) {
                        Text(debtor.avatarEmoji)
                            .font(.system(size: 32))
                            .frame(width: 48, height: 48)
                            .background(
                                Circle()
                                    .fill(AppColors.secondaryBackground)
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Nueva deuda para")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                            Text(debtor.name)
                                .font(.headline)
                                .foregroundColor(AppColors.primaryText)
                        }
                        
                        Spacer()
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppColors.accent.opacity(0.06))
                    )
                    
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Descripción del Artículo")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Ej: Teléfono iPhone 15, Préstamo en efectivo", text: $itemDescription)
                            .font(.body)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.secondaryBackground)
                            )
                    }
                    
                    // Amount
                    CurrencyInputField(label: "Monto Total (USD)", value: $amount)
                    
                    // Payment Plan
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Plan de Pagos")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        InstallmentPickerView(
                            paymentMode: $paymentMode,
                            installments: $installments,
                            frequency: $frequency
                        )
                    }
                    
                    // Start Date
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fecha de Inicio de Cobros")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        DatePicker("", selection: $startDate, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(AppColors.accent)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.secondaryBackground)
                            )
                    }
                    
                    // Summary
                    if amount > 0 {
                        VStack(spacing: 10) {
                            Text("Resumen del Cobro")
                                .sectionHeaderStyle()
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 8) {
                                SummaryRow(label: "Total", value: CurrencyFormatter.format(amount))
                                
                                if paymentMode == .installments {
                                    SummaryRow(label: "Cuotas", value: "\(installments) × \(CurrencyFormatter.format(amount / Double(installments)))")
                                    SummaryRow(label: "Frecuencia", value: frequency.displayName)
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.accent.opacity(0.06))
                            )
                        }
                    }
                    
                    // Save
                    Button {
                        viewModel.addDebtItem(
                            to: debtor,
                            description: itemDescription.trimmingCharacters(in: .whitespaces),
                            totalAmount: amount,
                            totalInstallments: paymentMode == .cash ? 1 : installments,
                            frequency: frequency,
                            startDate: startDate
                        )
                        dismiss()
                    } label: {
                        Text("Registrar Deuda")
                    }
                    .buttonStyle(PrimaryButtonStyle(color: AppColors.expense))
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(20)
            }
            .navigationTitle("Nueva Deuda")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundColor(AppColors.secondaryText)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Summary Row
struct SummaryRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppColors.primaryText)
        }
    }
}
