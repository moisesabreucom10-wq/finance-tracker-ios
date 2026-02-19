import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: ExpenseViewModel
    
    @State private var name = ""
    @State private var amount: Double = 0
    @State private var paymentMode: PaymentMode = .cash
    @State private var installments: Int = 2
    @State private var frequency: PaymentFrequency = .monthly
    @State private var startDate = Date()
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && amount > 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nombre del Gasto")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Ej: Laptop, Teléfono, Suscripción", text: $name)
                            .font(.body)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.secondaryBackground)
                            )
                    }
                    
                    // Amount
                    CurrencyInputField(label: "Precio Total", value: $amount)
                    
                    // Payment Mode
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Modalidad de Pago")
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
                        Text("Fecha de Inicio")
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
                    
                    // Summary Preview
                    if amount > 0 && paymentMode == .installments {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Resumen")
                                .sectionHeaderStyle()
                            
                            HStack {
                                Text("Cuota")
                                Spacer()
                                Text(CurrencyFormatter.format(amount / Double(installments)))
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(AppColors.accent)
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.accent.opacity(0.08))
                            )
                        }
                    }
                    
                    // Save Button
                    Button {
                        viewModel.addExpense(
                            name: name.trimmingCharacters(in: .whitespaces),
                            amount: amount,
                            paymentMode: paymentMode,
                            totalInstallments: paymentMode == .cash ? 1 : installments,
                            frequency: frequency,
                            startDate: startDate
                        )
                        dismiss()
                    } label: {
                        Text("Guardar Gasto")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(20)
            }
            .navigationTitle("Nuevo Gasto")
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
