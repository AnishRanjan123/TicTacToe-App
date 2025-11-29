import SwiftUI

enum Player {
    case human, computer
    case x, o
    
    var label: String {
        switch self {
        case .x: return "X"
        case .o: return "O"
        default: return ""
        }
    }
    
    var color: Color {
        switch self {
        case .x:
            // Dark Neon Cyan
            return Color(red: 0.0, green: 0.55, blue: 0.62)

        case .o:
            // Dark Neon Magenta
            return Color(red: 0.54, green: 0.0, blue: 0.43)

        default:
            return .white
        }
    }
}

struct Move {
    let player: Player
    let boardIndex: Int
    
    var indicator: String {
        return player == .x ? "xmark" : "circle"
    }
}

struct GameModel {
    var moves: [Move?] = Array(repeating: nil, count: 9)
    var activePlayer: Player = .x
    
    // Win patterns
    let winPatterns: Set<Set<Int>> = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
        [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
        [0, 4, 8], [2, 4, 6]             // Diagonals
    ]
    
    func checkWinCondition(in moves: [Move?]) -> Bool {
        for pattern in winPatterns {
            let playerMoves = moves.compactMap { $0 }.filter { $0.player == activePlayer }
            let playerPositions = Set(playerMoves.map { $0.boardIndex })
            
            if pattern.isSubset(of: playerPositions) {
                return true
            }
        }
        return false
    }
    
    func checkDrawCondition(in moves: [Move?]) -> Bool {
        return moves.compactMap { $0 }.count == 9
    }
}
