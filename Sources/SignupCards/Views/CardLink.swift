import SwiftUI

/// A quiet text button that is still easy to recognise and tap.
struct CardLink: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .underline()
                #if os(iOS)
                .frame(minHeight: 44)
                .contentShape(.rect)
                #endif
        }
        .buttonStyle(.plain)
    }
}
