import SwiftUI

enum FocusTheme {
    static let background = Color(red: 11/255, green: 16/255, blue: 24/255)
    static let card = Color(red: 21/255, green: 30/255, blue: 43/255)
    static let elevated = Color(red: 27/255, green: 42/255, blue: 64/255)
    static let accent = Color(red: 52/255, green: 120/255, blue: 246/255)
    static let success = Color(red: 38/255, green: 199/255, blue: 138/255)
    static let warning = Color(red: 244/255, green: 185/255, blue: 66/255)
    static let danger = Color(red: 240/255, green: 100/255, blue: 100/255)
    static let muted = Color(red: 154/255, green: 170/255, blue: 189/255)
}

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FocusTheme.background.ignoresSafeArea())
    }
}

extension View {
    func focusBackground() -> some View { modifier(ScreenBackground()) }
}

struct SectionTitle: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.white)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(FocusTheme.accent)
            }
        }
    }
}

struct FocusCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(FocusTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
