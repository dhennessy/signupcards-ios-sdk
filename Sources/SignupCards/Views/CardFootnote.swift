import SwiftUI

/// A quiet link below the form.
///
/// Macs ignore a link's tint and show it in blue. `Color.secondary` is needed too, because
/// `.secondary` alone would mean a fainter version of that blue.
struct CardFootnote: View {
    let label: String
    let destination: URL

    var body: some View {
        Link(destination: destination) {
            Text(label)
                .font(.footnote)
                .foregroundStyle(Color.secondary)
                .underline()
        }
    }
}
