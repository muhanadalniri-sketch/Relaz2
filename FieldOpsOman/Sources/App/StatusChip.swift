
import SwiftUI

enum WOStatus: String, CaseIterable, Identifiable {
    case Open, WaitForApproval, Approved, Completed
    var id: String { rawValue }
}

struct StatusChip: View {
    var text: LocalizedStringKey
    var color: Color
    
    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(color.opacity(0.18))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .accessibilityLabel(Text(text))
    }
}

extension WOStatus {
    var localizedKey: LocalizedStringKey {
        switch self {
        case .Open: return "status.open"
        case .WaitForApproval: return "status.wait"
        case .Approved: return "status.approved"
        case .Completed: return "status.completed"
        }
    }
    var color: Color {
        guard DesignTokens.useSemanticStatusColors else {
            return .gray
        }
        switch self {
        case .Open: return DesignTokens.Semantic.open
        case .WaitForApproval: return DesignTokens.Semantic.wait
        case .Approved: return DesignTokens.Semantic.approved
        case .Completed: return DesignTokens.Semantic.completed
        }
    }
}
