import SwiftUI

struct ConfettiView: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<50) { _ in
                ConfettiPiece()
            }
        }
        .ignoresSafeArea()
    }
}

struct ConfettiPiece: View {
    @State private var location: CGPoint = CGPoint(x: CGFloat.random(in: 0...UIScreen.main.bounds.width), y: -20)
    @State private var rotation: Double = Double.random(in: 0...360)
    
    let colors: [Color] = [.red, .blue, .green, .yellow, .pink, .purple, .orange]
    let size: CGFloat = CGFloat.random(in: 10...20)
    
    var body: some View {
        Rectangle()
            .fill(colors.randomElement()!)
            .frame(width: size, height: size * 0.6) // Rectangular "torn paper" look
            .position(location)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(Animation.linear(duration: Double.random(in: 3...6))
                                .repeatForever(autoreverses: false)) {
                    location.y = UIScreen.main.bounds.height + 100
                    rotation += 360
                }
            }
    }
}

struct ConfettiView_Previews: PreviewProvider {
    static var previews: some View {
        ConfettiView()
            .background(Color.black)
    }
}
