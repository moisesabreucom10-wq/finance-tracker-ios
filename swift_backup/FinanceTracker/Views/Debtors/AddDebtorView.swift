import SwiftUI

struct AddDebtorView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: DebtorViewModel
    
    @State private var name = ""
    @State private var selectedEmoji = "👤"
    
    private let emojiOptions = ["👤", "👨", "👩", "🧑", "👦", "👧", "🧔", "👨‍💼", "👩‍💼", "🧑‍💻", "👷", "🦸", "🤝", "💼", "🏢", "🏠"]
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    // Avatar Preview
                    VStack(spacing: 12) {
                        Text(selectedEmoji)
                            .font(.system(size: 72))
                            .frame(width: 110, height: 110)
                            .background(
                                Circle()
                                    .fill(AppColors.secondaryBackground)
                                    .shadow(color: AppColors.accent.opacity(0.15), radius: 12)
                            )
                        
                        Text("Selecciona un avatar")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    .padding(.top, 8)
                    
                    // Emoji Grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 8), spacing: 12) {
                        ForEach(emojiOptions, id: \.self) { emoji in
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedEmoji = emoji
                                }
                            } label: {
                                Text(emoji)
                                    .font(.system(size: 28))
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Circle()
                                            .fill(selectedEmoji == emoji ? AppColors.accent.opacity(0.2) : Color.clear)
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(selectedEmoji == emoji ? AppColors.accent : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 8)
                    
                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nombre del Moroso")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(AppColors.secondaryText)
                        
                        TextField("Nombre completo", text: $name)
                            .font(.body)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColors.secondaryBackground)
                            )
                    }
                    
                    // Save
                    Button {
                        viewModel.addDebtor(
                            name: name.trimmingCharacters(in: .whitespaces),
                            emoji: selectedEmoji
                        )
                        dismiss()
                    } label: {
                        Text("Agregar Moroso")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(20)
            }
            .navigationTitle("Nuevo Moroso")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundColor(AppColors.secondaryText)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
