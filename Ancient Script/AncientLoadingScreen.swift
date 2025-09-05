import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Креативное sci-fi колесо загрузки

struct AncientLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var animate = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Градиентный фон с мягким свечением
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#FC8162"),
                        Color(hex: "#FFB677"),
                        Color(hex: "#FF5E62"),
                        Color(hex: "#FFEDBC")
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .overlay(
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "#FC8162").opacity(0.18),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: geo.size.width * 0.7
                            )
                        )
                        .frame(width: geo.size.width * 1.1, height: geo.size.width * 1.1)
                        .offset(x: geo.size.width * 0.25, y: -geo.size.height * 0.22)
                )

                VStack {
                    Spacer()
                    ZStack {
                        // Внешнее мягкое свечение
                        Circle()
                            .stroke(
                                RadialGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "#FC8162").opacity(0.45),
                                        Color.clear
                                    ]),
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: min(geo.size.width, geo.size.height) * 0.28
                                ),
                                lineWidth: 32
                            )
                            .frame(width: min(geo.size.width, geo.size.height) * 0.54,
                                   height: min(geo.size.width, geo.size.height) * 0.54)
                            .blur(radius: 8)
                            .opacity(0.7)

                        // Динамические сегменты (анимированные дуги)
                        AncientSegmentedWheel(progress: progress, animate: $animate)
                            .frame(width: min(geo.size.width, geo.size.height) * 0.44,
                                   height: min(geo.size.width, geo.size.height) * 0.44)

                        // Вращающееся свечение
                        RotatingGlow(animate: $animate)
                            .frame(width: min(geo.size.width, geo.size.height) * 0.44,
                                   height: min(geo.size.width, geo.size.height) * 0.44)

                        // Логотип в центре
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: min(geo.size.width, geo.size.height) * 0.18)
                            .shadow(color: Color(hex: "#FC8162").opacity(0.7), radius: 16, y: 4)

                        // Проценты и надпись в центре
                        VStack(spacing: 0) {
                            Text("\(progressPercentage)%")
                                .font(.system(size: 38, weight: .heavy, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color.white, Color(hex: "#FC8162")
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .shadow(color: Color(hex: "#FC8162").opacity(0.7), radius: 8, y: 2)
                                .transition(.scale.combined(with: .opacity))
                            Text("ANCIENT LOADING")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.85))
                                .shadow(color: Color(hex: "#FC8162").opacity(0.5), radius: 4, y: 1)
                        }
                    }
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .onAppear { animate = true }
        }
    }
}

// MARK: - Динамические сегменты sci-fi колеса

struct AncientSegmentedWheel: View {
    let progress: Double
    @Binding var animate: Bool

    let segmentCount = 16

    var body: some View {
        ZStack {
            ForEach(0..<segmentCount, id: \.self) { i in
                let angle = Double(i) / Double(segmentCount)
                let isActive = angle < progress
                let baseColor = Color(hex: "#FC8162")
                let highlight = Color(hex: "#FFEDBC")
                let color = isActive
                    ? LinearGradient(
                        gradient: Gradient(colors: [
                            baseColor,
                            highlight.opacity(0.8),
                            baseColor.opacity(0.7)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    : LinearGradient(
                        gradient: Gradient(colors: [
                            baseColor.opacity(0.18),
                            Color.white.opacity(0.08)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                Capsule()
                    .fill(color)
                    .frame(width: 18, height: isActive ? 54 : 38)
                    .opacity(isActive ? 1 : 0.45)
                    .scaleEffect(animate && isActive ? 1.08 : 1.0)
                    .shadow(color: isActive ? baseColor.opacity(0.35) : .clear, radius: 8)
                    .rotationEffect(.degrees(Double(i) / Double(segmentCount) * 360))
                    .offset(y: -70)
                    .animation(
                        .easeInOut(duration: 0.5)
                            .delay(isActive ? Double(i) * 0.03 : 0),
                        value: progress
                    )
            }
        }
    }
}

// MARK: - Вращающееся свечение

struct RotatingGlow: View {
    @Binding var animate: Bool
    @State private var rotation: Double = 0

    var body: some View {
        Circle()
            .stroke(
                AngularGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        Color(hex: "#FFEDBC").opacity(0.5),
                        Color.clear,
                        Color(hex: "#FC8162").opacity(0.3),
                        Color.clear
                    ]),
                    center: .center
                ),
                lineWidth: 14
            )
            .blur(radius: 6)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(Animation.linear(duration: 2.8).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
    }
}

// MARK: - Фоновые представления

struct AncientBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        // ...existing code...
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Превью

#Preview("Vertical") {
    AncientLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    AncientLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
