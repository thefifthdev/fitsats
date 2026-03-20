// ErrorDetailView.swift — Full error detail sheet

import SwiftUI

struct ErrorDetailView: View {
    let message: String
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Error Details")
                    .font(.system(size: 12, weight: .bold))
                Spacer()
                Button(action: onClose) {
                    Text("Close")
                        .font(.system(size: 10, weight: .semibold))
                }
                .buttonStyle(.plain)
            }

            ScrollView {
                Text(message)
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(10)
    }
}

