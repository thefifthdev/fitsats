// SplashView.swift — Unique animated Stacks-branded loader

import SwiftUI

struct SplashView: View {
    let onComplete: () -> Void

    @State private var ringScale: CGFloat = 0.3
    @State private var ringOpacity: Double = 0
    @State private var innerScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var titleOffset: CGFloat = 20
    @State private var titleOpacity: Double = 0
    @State private var pulseRing: CGFloat = 1.0
    @State private var particles: [ParticleData] = ParticleData.generate(count: 8)
    @State private var particlesVisible = false
    @State private var boltRotation: Double = -15
    @State private var shimmerOffset: CGFloat = -200
    @State private var completed = false

    let stacksOrange = Color(red: 0.91, green: 0.28, blue: 0.04)
    let stacksDark   = Color(red: 0.06, green: 0.06, blue: 0.10)

    var body: some View {
        ZStack {
            // Deep dark Stacks background
            stacksDark.ignoresSafeArea()

            // Radial glow
            RadialGradient(
                colors: [stacksOrange.opacity(0.15), .clear],
                center: .center,
                startRadius: 10,
                endRadius: 90
            )
            .scaleEffect(ringScale)
            .opacity(ringOpacity)
            .ignoresSafeArea()

            // Particle ring
            ForEach(particles) { particle in
                Circle()
                    .fill(stacksOrange.opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .offset(x: particlesVisible ? particle.x : 0,
                            y: particlesVisible ? particle.y : 0)
                    .scaleEffect(particlesVisible ? 1 : 0.1)
                    .opacity(particlesVisible ? particle.opacity : 0)
                    .animation(
                        .spring(response: 0.7, dampingFraction: 0.6)
                        .delay(particle.delay),
                        value: particlesVisible
                    )
            }

            // Outer pulse ring
            Circle()
                .strokeBorder(stacksOrange.opacity(0.3), lineWidth: 1.5)
                .frame(width: 100, height: 100)
                .scaleEffect(pulseRing)
                .opacity(2 - pulseRing)

            // Main logo container
            ZStack {
                // Background circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                stacksOrange.opacity(0.9),
                                Color(red: 1.0, green: 0.5, blue: 0.1).opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                    .shadow(color: stacksOrange.opacity(0.6), radius: 12, x: 0, y: 4)
                    .scaleEffect(innerScale)

                // Shimmer overlay
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.4), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 30, height: 58)
                    .offset(x: shimmerOffset)
                    .clipShape(Circle().size(width: 58, height: 58))
                    .scaleEffect(innerScale)

                // Lightning bolt
                Image(systemName: "bolt.fill")
                    .font(.system(size: 26, weight: .black))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(boltRotation))
                    .scaleEffect(innerScale)
                    .opacity(logoOpacity)
            }

            // Title
            VStack(spacing: 2) {
                Spacer()
                    .frame(height: 90)
                Text("FitSats")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, stacksOrange.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(y: titleOffset)
                    .opacity(titleOpacity)

                Text("on Stacks Bitcoin")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(stacksOrange.opacity(0.8))
                    .tracking(2)
                    .offset(y: titleOffset)
                    .opacity(titleOpacity * 0.8)
            }
        }
        .onAppear {
            runSplashSequence()
        }
    }

    private func runSplashSequence() {
        // Step 1: Glow expands
        withAnimation(.easeOut(duration: 0.5)) {
            ringScale = 1.2
            ringOpacity = 1
        }

        // Step 2: Inner circle pops in
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) {
            innerScale = 1.0
        }

        // Step 3: Bolt appears with slight rotation settle
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.4)) {
            logoOpacity = 1
            boltRotation = 0
        }

        // Step 4: Particles burst
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            particlesVisible = true
        }

        // Step 5: Title slides up
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6)) {
            titleOffset = 0
            titleOpacity = 1
        }

        // Step 6: Shimmer sweep
        withAnimation(.easeInOut(duration: 0.8).delay(0.8)) {
            shimmerOffset = 200
        }

        // Step 7: Pulse ring
        withAnimation(.easeOut(duration: 1.2).delay(0.3).repeatForever(autoreverses: false)) {
            pulseRing = 1.8
        }

        // Step 8: Complete after 2.2s
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            guard !completed else { return }
            completed = true
            onComplete()
        }
    }
}

struct ParticleData: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
    let delay: Double

    static func generate(count: Int) -> [ParticleData] {
        (0..<count).map { i in
            let angle = (Double(i) / Double(count)) * 2 * .pi
            let radius = CGFloat.random(in: 45...65)
            return ParticleData(
                x: radius * CGFloat(cos(angle)),
                y: radius * CGFloat(sin(angle)),
                size: CGFloat.random(in: 2...5),
                opacity: Double.random(in: 0.4...0.9),
                delay: Double(i) * 0.05
            )
        }
    }
}
