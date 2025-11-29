import SwiftUI
import Combine

final class GameViewModel: ObservableObject {
    // Removed manual objectWillChange to allow @Published to work automatically
    
    // @Published properties automatically handle change notifications, so we don't need manual objectWillChange
    @Published var moves: [Move?] = Array(repeating: nil, count: 9)
    @Published var isGameboardDisabled = false
    @Published var alertItem: AlertItem?
    @Published var showConfetti = false
    
    // Using the model for logic, but keeping state here for simplicity in this small app
    // In a larger app, we'd wrap GameModel entirely.
    // For this specific implementation, I'll keep the logic helper here or use the struct.
    // Let's use the struct logic we defined in GameModel for cleanliness.
    private var model = GameModel()
    
    func processPlayerMove(for position: Int) {
        
        // 1. Human move processing
        if isSquareOccupied(in: moves, forIndex: position) { return }
        
        moves[position] = Move(player: .x, boardIndex: position)
        
        // 2. Check for win or draw
        if checkWinCondition(for: .x, in: moves) {
            alertItem = AlertContext.humanWin
            return
        }
        
        if checkDrawCondition(in: moves) {
            alertItem = AlertContext.draw
            return
        }
        
        isGameboardDisabled = true
        
        // 3. Computer move processing (simulated for now as "Player 2" or actual AI)
        // The requirement says "Two-player game on the same device".
        // So we just switch turns instead of AI.
        
        // SWITCH TURN LOGIC for Local Multiplayer
        // If it was X, now it's O.
        // Wait, the requirement is "Two-player game on the same device".
        // So I should NOT disable the board for AI.
        // I need to track active player.
        
        changePlayer()
    }
    
    // MARK: - Local Multiplayer Logic
    
    @Published var activePlayer: Player = .x
    
    func processMove(for position: Int) {
        if isSquareOccupied(in: moves, forIndex: position) { return }
        
        moves[position] = Move(player: activePlayer, boardIndex: position)
        
        if checkWinCondition(for: activePlayer, in: moves) {
            alertItem = AlertContext.win(for: activePlayer)
            showConfetti = true
            return
        }
        
        if checkDrawCondition(in: moves) {
            alertItem = AlertContext.draw
            return
        }
        
        changePlayer()
    }
    
    func changePlayer() {
        activePlayer = (activePlayer == .x) ? .o : .x
    }
    
    // MARK: - Game Logic Helpers
    
    func isSquareOccupied(in moves: [Move?], forIndex index: Int) -> Bool {
        return moves[index] != nil
    }
    
    func checkWinCondition(for player: Player, in moves: [Move?]) -> Bool {
        let winPatterns: Set<Set<Int>> = [
            [0, 1, 2], [3, 4, 5], [6, 7, 8],
            [0, 3, 6], [1, 4, 7], [2, 5, 8],
            [0, 4, 8], [2, 4, 6]
        ]
        
        let playerMoves = moves.compactMap { $0 }.filter { $0.player == player }
        let playerPositions = Set(playerMoves.map { $0.boardIndex })
        
        for pattern in winPatterns {
            if pattern.isSubset(of: playerPositions) { return true }
        }
        
        return false
    }
    
    func checkDrawCondition(in moves: [Move?]) -> Bool {
        return moves.compactMap { $0 }.count == 9
    }
    
    func resetGame() {
        moves = Array(repeating: nil, count: 9)
        activePlayer = .x
        showConfetti = false
    }
}

// MARK: - Alerts

struct AlertItem: Identifiable {
    let id = UUID()
    var title: Text
    var message: Text
    var buttonTitle: Text
}

struct AlertContext {
    static let humanWin = AlertItem(title: Text("You Win!"),
                                    message: Text("You are so smart. You beat your own AI."),
                                    buttonTitle: Text("Hell yeah"))
    
    static let draw     = AlertItem(title: Text("Draw"),
                                    message: Text("What a battle of wits we have here..."),
                                    buttonTitle: Text("Try Again"))
    
    static func win(for player: Player) -> AlertItem {
        return AlertItem(title: Text("\(player.label) Wins!"),
                         message: Text("Congratulations to Player \(player.label)."),
                         buttonTitle: Text("Rematch"))
    }
}
