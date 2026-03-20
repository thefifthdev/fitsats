// Toasts.swift — Error and TX confirmation overlays

import SwiftUI

struct ErrorToast: View {
    let message: String
    let onDismiss: () -> Void
    let onTap: () -> Void
    @State private var isPinned = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 10))
                .foregroundStyle(.white)
            Text(message)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
            }.buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.8, green: 0.15, blue: 0.15).opacity(0.95))
                .shadow(color: .black.opacity(0.4), radius: 6, y: 3)
        )
        .padding(.horizontal, 6)
        .padding(.top, 2)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                if !isPinned { onDismiss() }
            }
        }
        .onTapGesture {
            isPinned = true
            onTap()
        }
    }
}

struct TxToast: View {
    let hash: String
    let onDismiss: () -> Void
    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 10))
                .foregroundStyle(stacksOrange)
            VStack(alignment: .leading, spacing: 1) {
                Text("TX Submitted")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                Text("\(hash.prefix(14))...")
                    .font(.system(size: 7, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 8))
                    .foregroundStyle(.white.opacity(0.4))
            }.buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.06, green: 0.06, blue: 0.10).opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(stacksOrange.opacity(0.4), lineWidth: 0.5)
                )
                .shadow(color: stacksOrange.opacity(0.3), radius: 6, y: 3)
        )
        .padding(.horizontal, 6)
        .padding(.top, 2)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) { onDismiss() }
        }
    }
}

// Pulsing loader for full-screen loading states
struct StacksLoader: View {
    @State private var pulse = false
    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .strokeBorder(stacksOrange.opacity(pulse ? 0 : (0.5 - Double(i) * 0.15)), lineWidth: 1.5)
                        .frame(width: 28 + CGFloat(i * 16), height: 28 + CGFloat(i * 16))
                        .scaleEffect(pulse ? 1.4 : 1.0)
                        .animation(
                            .easeOut(duration: 1.0).repeatForever(autoreverses: false).delay(Double(i) * 0.25),
                            value: pulse
                        )
                }
                Image(systemName: "bolt.fill")
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(stacksOrange)
            }
            .frame(width: 60, height: 60)
        }
        .onAppear { pulse = true }
    }
}
