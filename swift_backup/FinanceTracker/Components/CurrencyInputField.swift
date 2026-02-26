import SwiftUI

struct CurrencyInputField: View {
    let label: String
    @Binding var value: Double
    @State private var textValue: String = ""
    @FocusState private var isFocused: Bool
    
    init(label: String, value: Binding<Double>) {
        self.label = label
        self._value = value
        self._textValue = State(initialValue: value.wrappedValue > 0 ? String(format: "%.2f", value.wrappedValue) : "")
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppColors.secondaryText)
            
            HStack(spacing: 8) {
                Text("$")
                    .font(.title2.weight(.bold))
                    .foregroundColor(AppColors.accent)
                
                TextField("0.00", text: $textValue)
                    .font(.title2.weight(.semibold).monospacedDigit())
                    .keyboardType(.decimalPad)
                    .focused($isFocused)
                    .onChange(of: textValue) { _, newValue in
                        let filtered = newValue.filter { "0123456789.".contains($0) }
                        if filtered != newValue {
                            textValue = filtered
                        }
                        value = Double(filtered) ?? 0
                    }
                
                Text("USD")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppColors.secondaryText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(AppColors.secondaryBackground)
                    )
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppColors.secondaryBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isFocused ? AppColors.accent : .clear, lineWidth: 2)
            )
        }
    }
}
