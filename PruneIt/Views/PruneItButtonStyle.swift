import SwiftUI

/// The one button style for every action in PruneIt.
///
/// - Roles: `.primary` is the one main action on a screen or sheet. `.secondary`
///   is every other action (Cancel, Scan). `.destructive` confirms a move to
///   Trash. `.quiet` is an inline, low-weight action. `.soft` is a quiet action
///   that needs a visible edge, such as a way back that lines up with a heading.
/// - Sizes: `.small` (24pt) for rows and notices, `.regular` (30pt) for the
///   toolbar, sheets and Settings, `.large` (38pt) for onboarding and the
///   cleanup celebration.
///
/// Every action is a pill (an icon-only button is the square-width case, a
/// circle). Controls that hold a value (pickers, fields,
/// segmented controls) use a rounded rectangle instead, so shape alone tells an
/// action from a setting.
struct PruneItButtonStyle: ButtonStyle {
    enum Role {
        case primary
        case secondary
        case destructive
        case quiet
        /// A light fill with no outline, so it reads lighter than `.secondary`
        /// but keeps an edge that lines up with the text beside it.
        case soft
    }

    enum Size {
        case small
        case regular
        case large
    }

    enum Width: Equatable {
        /// Hug the label.
        case fit
        /// Stretch to the available width.
        case fill
        /// A fixed width, for stacked actions that should line up (onboarding).
        case fixed(CGFloat)
        /// As wide as it is tall, so the pill becomes a circle. For icon-only
        /// buttons: give the label a `Label` with `.labelStyle(.iconOnly)` so
        /// VoiceOver still reads its title, and a `.help` tooltip.
        case square
    }

    var role: Role = .secondary
    var size: Size = .regular
    var width: Width = .fit

    func makeBody(configuration: Configuration) -> some View {
        PruneItButtonBody(configuration: configuration, role: role, size: size, width: width)
    }
}

extension ButtonStyle where Self == PruneItButtonStyle {
    static func pruneIt(
        _ role: PruneItButtonStyle.Role = .secondary,
        size: PruneItButtonStyle.Size = .regular,
        width: PruneItButtonStyle.Width = .fit
    ) -> PruneItButtonStyle {
        PruneItButtonStyle(role: role, size: size, width: width)
    }
}

private struct PruneItButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let role: PruneItButtonStyle.Role
    let size: PruneItButtonStyle.Size
    let width: PruneItButtonStyle.Width

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHovering = false

    var body: some View {
        sizedLabel
            .font(font)
            .foregroundStyle(foreground)
            .tint(foreground)
            .lineLimit(1)
            .fixedSize(horizontal: shouldFixHorizontalSize, vertical: false)
            .padding(.horizontal, isSquare ? 0 : horizontalPadding)
            .frame(height: height)
            .fixedSize(horizontal: shouldFixHorizontalSize, vertical: true)
            .modifier(ButtonSurface(role: role, fill: background, border: border))
            .contentShape(Capsule(style: .continuous))
            .opacity(isEnabled ? 1 : 0.45)
            .layoutPriority(1)
            .onHover { isHovering = $0 }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: isHovering)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: isEnabled)
    }

    @ViewBuilder
    private var sizedLabel: some View {
        switch width {
        case .fit:
            configuration.label
                .fixedSize(horizontal: true, vertical: false)
        case .fill:
            configuration.label.frame(maxWidth: .infinity)
        case .fixed(let value):
            configuration.label
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: max(0, value - horizontalPadding * 2))
        case .square:
            configuration.label.frame(width: height)
        }
    }

    private var isSquare: Bool {
        if case .square = width { return true }
        return false
    }

    private var shouldFixHorizontalSize: Bool {
        switch width {
        case .fit, .fixed: return true
        case .fill, .square: return false
        }
    }

    private var height: CGFloat {
        switch size {
        case .small: 24
        case .regular: 30
        case .large: 38
        }
    }

    private var horizontalPadding: CGFloat {
        switch size {
        case .small: 10
        case .regular: 14
        case .large: 20
        }
    }

    private var font: Font {
        switch size {
        case .small: AppStyle.Typography.callout.weight(.semibold)
        case .regular: AppStyle.Typography.headline
        case .large: AppStyle.Typography.sectionTitle
        }
    }

    private var isActive: Bool { isEnabled && isHovering }

    private var foreground: Color {
        switch role {
        case .primary: AppColors.onActionPrimary
        case .secondary: AppColors.textPrimary
        case .destructive: .white
        case .quiet, .soft: isActive ? AppColors.textPrimary : AppColors.textSecondary
        }
    }

    private var background: Color {
        let pressed = configuration.isPressed
        switch role {
        case .primary:
            return pressed ? AppColors.actionPrimaryPressed : (isActive ? AppColors.actionPrimaryHover : AppColors.actionPrimary)
        case .secondary:
            return pressed ? AppColors.fillSecondaryPressed : (isActive ? AppColors.fillSecondaryHover : AppColors.fillSecondary)
        case .destructive:
            return pressed ? AppColors.actionDestructivePressed : (isActive ? AppColors.actionDestructiveHover : AppColors.actionDestructive)
        case .quiet:
            return pressed ? AppColors.fillSecondaryPressed : (isActive ? AppColors.fillSecondaryHover : .clear)
        case .soft:
            return pressed ? AppColors.fillSecondaryPressed : (isActive ? AppColors.fillSecondaryHover : AppColors.fillSecondary)
        }
    }

    private var border: Color? {
        role == .secondary ? AppColors.borderStrong : nil
    }
}

/// The button's surface. Secondary and soft actions take the system's interactive
/// Liquid Glass on macOS 26+, so they respond to press and pointer the way system
/// controls do; the solid primary and destructive fills, and every pre-26 system,
/// keep the app's own flat fills.
private struct ButtonSurface: ViewModifier {
    let role: PruneItButtonStyle.Role
    let fill: Color
    let border: Color?

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *), role == .secondary || role == .soft {
            content.glassEffect(.regular.interactive(), in: Capsule(style: .continuous))
        } else {
            content
                .background(fill, in: Capsule(style: .continuous))
                .overlay {
                    if let border {
                        Capsule(style: .continuous).strokeBorder(border, lineWidth: 1)
                    }
                }
        }
    }
}
