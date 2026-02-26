import SwiftUI

struct InstallmentPickerView: View {
    @Binding var paymentMode: PaymentMode
    @Binding var installments: Int
    @Binding var frequency: PaymentFrequency
    
    var body: some View {
        VStack(spacing: 16) {
            // Payment Mode Toggle
            HStack(spacing: 0) {
                ForEach(PaymentMode.allCases, id: \.self) { mode in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            paymentMode = mode
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mode.icon)
                                .font(.subheadline)
                            Text(mode.displayName)
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundColor(paymentMode == mode ? .white : AppColors.primaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(paymentMode == mode ? AppColors.accent : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppColors.secondaryBackground)
            )
            
            // Installment Options (shown only for installments mode)
            if paymentMode == .installments {
                VStack(spacing: 14) {
                    // Number of installments
                    HStack {
                        Label("Cuotas", systemImage: "number.square.fill")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        Spacer()
                        
                        HStack(spacing: 12) {
                            Button {
                                if installments > 1 { installments -= 1 }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(installments > 1 ? AppColors.accent : AppColors.tertiaryText)
                            }
                            .disabled(installments <= 1)
                            
                            Text("\(installments)")
                                .font(.title3.weight(.bold).monospacedDigit())
                                .frame(minWidth: 36)
                            
                            Button {
                                if installments < 120 { installments += 1 }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(AppColors.accent)
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Frequency
                    HStack {
                        Label("Frecuencia", systemImage: "calendar.badge.clock")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        Spacer()
                        
                        Picker("", selection: $frequency) {
                            ForEach(PaymentFrequency.allCases, id: \.self) { freq in
                                Text(freq.displayName).tag(freq)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(AppColors.accent)
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppColors.secondaryBackground)
                )
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity
                ))
            }
        }
    }
}
