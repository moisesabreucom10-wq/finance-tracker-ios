import SwiftUI

struct ProgressCardView: View {
    let title: String
    let subtitle: String
    let progress: Double
    let current: String
    let total: String
    var accentColor: Color = AppColors.accent
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(AppColors.primaryText)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Text("\(Int(animatedProgress * 100))%")
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundColor(accentColor)
                    .contentTransition(.numericText())
            }
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(accentColor.opacity(0.15))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accentColor.opacity(0.7), accentColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * animatedProgress), height: 8)
                }
            }
            .frame(height: 8)
            
            // Bottom labels
            HStack {
                Text(current)
                    .font(.caption2.weight(.medium))
                    .foregroundColor(AppColors.secondaryText)
                
                Spacer()
                
                Text(total)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(accentColor)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.75).delay(0.1)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                animatedProgress = newValue
            }
        }
    }
}
