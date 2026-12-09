import SwiftUI

extension Color {
    static let homieScreen = Color("Screen")
    static let homieGrouped = Color("GroupedBackground")
    static let homieSurface = Color("Surface")
    static let homieRaised = Color("SurfaceRaised")
    static let homieText = Color("TextPrimary")
    static let homieSecondary = Color("TextSecondary")
    static let homieButton = Color("ButtonPrimary")
    static let homieAccent = Color("AccentGreen")
    static let homieSoftGreen = Color("SoftGreen")
    static let homieHighlight = Color("Highlight")
    static let homieUrgent = Color("UrgentRed")
    static let homieUrgentBackground = Color("UrgentBackground")
    static let homieTaskGreen = Color("TaskGreen")
    static let homieTaskRed = Color("TaskRed")
    static let homieUnread = Color("UnreadGreen")
    static let homieBorder = Color("Border")
    static let homieDisabled = Color("Disabled")
    static let homieChatMine = Color("ChatMine")
    static let homieChat = Color("ChatHomie")
    static let homieProgressTrack = Color("ProgressTrack")
    static let homieTabSelection = Color("TabSelection")
}

extension ShapeStyle where Self == Color {
    static var homieScreen: Color { Color.homieScreen }
    static var homieGrouped: Color { Color.homieGrouped }
    static var homieSurface: Color { Color.homieSurface }
    static var homieRaised: Color { Color.homieRaised }
    static var homieText: Color { Color.homieText }
    static var homieSecondary: Color { Color.homieSecondary }
    static var homieButton: Color { Color.homieButton }
    static var homieAccent: Color { Color.homieAccent }
    static var homieSoftGreen: Color { Color.homieSoftGreen }
    static var homieHighlight: Color { Color.homieHighlight }
    static var homieUrgent: Color { Color.homieUrgent }
    static var homieUrgentBackground: Color { Color.homieUrgentBackground }
    static var homieTaskGreen: Color { Color.homieTaskGreen }
    static var homieTaskRed: Color { Color.homieTaskRed }
    static var homieUnread: Color { Color.homieUnread }
    static var homieBorder: Color { Color.homieBorder }
    static var homieDisabled: Color { Color.homieDisabled }
    static var homieChatMine: Color { Color.homieChatMine }
    static var homieChat: Color { Color.homieChat }
    static var homieProgressTrack: Color { Color.homieProgressTrack }
    static var homieTabSelection: Color { Color.homieTabSelection }
}

enum HomieMetric {
    static let screenPadding: CGFloat = 16
    static let itemSpacing: CGFloat = 10
    static let cardRadius: CGFloat = 16
    static let fieldRadius: CGFloat = 13
    static let largeRadius: CGFloat = 20
    static let buttonHeight: CGFloat = 50
}

struct HomieCardModifier: ViewModifier {
    var color: Color = .homieRaised
    var radius: CGFloat = HomieMetric.cardRadius

    func body(content: Content) -> some View {
        content
            .background(color, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

extension View {
    func homieCard(color: Color = .homieRaised, radius: CGFloat = HomieMetric.cardRadius) -> some View {
        modifier(HomieCardModifier(color: color, radius: radius))
    }

    func homieScreenBackground(_ color: Color = .homieGrouped) -> some View {
        background(color.ignoresSafeArea())
    }

    func homieNavigationStyle() -> some View {
        tint(.homieText)
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(width: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(width: bounds.width, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(width: CGFloat, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var usedWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            usedWidth = max(usedWidth, x - spacing)
        }
        return (CGSize(width: min(width, usedWidth), height: y + rowHeight), positions)
    }
}

struct HomieChip: View {
    var title: String
    var selected = false
    var action: (() -> Void)?

    var body: some View {
        Group {
            if let action {
                Button(title, action: action)
            } else {
                Text(title)
            }
        }
        .font(.body)
        .foregroundStyle(selected ? Color.white : Color.homieText)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(selected ? Color.homieButton : Color.homieRaised, in: Capsule())
        .buttonStyle(.plain)
    }
}

