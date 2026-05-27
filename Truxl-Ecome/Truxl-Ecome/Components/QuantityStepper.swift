import SwiftUI

struct QuantityStepper: View {
    let quantity: Int
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button {
                onChange(max(1, quantity - 1))
            } label: {
                Image(systemName: "minus")
                    .frame(width: 34, height: 34)
            }
            .disabled(quantity <= 1)

            Text("\(quantity)")
                .font(.headline.monospacedDigit())
                .frame(minWidth: 24)

            Button {
                onChange(quantity + 1)
            } label: {
                Image(systemName: "plus")
                    .frame(width: 34, height: 34)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}
