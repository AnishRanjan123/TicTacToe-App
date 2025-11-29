import SwiftUI

struct TicTacToeView: View {
    
    @StateObject private var viewModel = GameViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background Gradient
                LinearGradient(gradient: Gradient(colors: [Color.black, Color.pink]),
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                if viewModel.showConfetti {
                    ConfettiView()
                        .zIndex(1) // Ensure it's above the background but below alerts if possible (alerts are system level)
                }
                
                VStack {
                    Spacer()
                    
                    // Title / Status
                    Text("Tic Tac Toe")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.bottom, 20)
                    
                    Text(viewModel.activePlayer == .x ? "Player X's Turn" : "Player O's Turn")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.0, green: 0.9, blue: 1.0))
                        .padding(.bottom, 40)
                        .animation(.easeInOut, value: viewModel.activePlayer)
                    
                    // Game Grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 15) {
                        ForEach(0..<9) { i in
                            ZStack {
                                // Cell Background
                                RoundedRectangle(cornerRadius: 15)
                                    .foregroundColor(Color.white) // Fixed: Was Color(.systemBackground) which is invalid
                                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 5)
                                    .aspectRatio(1, contentMode: .fit)
                                
                                // Player Indicator
                                if let move = viewModel.moves[i] {
                                    Image(systemName: move.indicator)
                                        .resizable()
                                        .frame(width: 40, height: 40)
                                        .foregroundColor(move.player.color)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .onTapGesture {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.5, blendDuration: 0.5)) {
                                    viewModel.processMove(for: i)
                                }
                            }
                        }
                    }
                    .padding()
                    .disabled(viewModel.isGameboardDisabled)
                    
                    Spacer()
                    
                    // Restart Button
                    Button(action: {
                        withAnimation {
                            viewModel.resetGame()
                        }
                    }) {
                        Text("Restart Game")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 200)
                            .background(
                                LinearGradient(gradient: Gradient(colors: [Color.pink, Color.black]),
                                               startPoint: .leading,
                                               endPoint: .trailing)
                            )
                            .cornerRadius(20)
                            .shadow(radius: 10)
                    }
                    .padding(.bottom, 50)
                }
            }
            .alert(item: $viewModel.alertItem) { alertItem in
                Alert(title: alertItem.title,
                      message: alertItem.message,
                      dismissButton: .default(alertItem.buttonTitle, action: { viewModel.resetGame() }))
            }
        }
    }
}

struct TicTacToeView_Previews: PreviewProvider {
    static var previews: some View {
        TicTacToeView()
    }
}
