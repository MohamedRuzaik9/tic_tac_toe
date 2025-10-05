// Student Name : Mohamed Ruzaik
// Student ID   : 10686380

import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/models/game_models.dart';
import 'package:tic_tac_toe/models/game_logic.dart';
import 'package:tic_tac_toe/models/ai.dart';

void main() {
  group('Game Logic Tests', () {
    //1. Validation
  
    test('valid moves and invalid moves', () {
      var s = GameState.initial();

      expect(isValidMove(s, 0, 0), isTrue);
      s = applyMove(s, 0, 0); // place X
      expect(isValidMove(s, 0, 0), isFalse); 
      expect(isValidMove(s, -1, 0), isFalse); 
      expect(isValidMove(s, 3, 3), isFalse); 
    });

    // 2. Apply Move & Turn Flow
    test('applyMove updates board and alternates players', () {
      var s = GameState.initial();
      s = applyMove(s, 1, 1); // X plays center
      expect(s.board[4], Player.x);
      expect(s.current, Player.o); // should switch
    });

    // 3. WINNER DETECTION
     test('row win detection (X wins top row)', () {
      var s = GameState.initial();
      s = applyMove(s, 0, 0); // X
      s = applyMove(s, 1, 0); // O
      s = applyMove(s, 0, 1); // X
      s = applyMove(s, 1, 1); // O
      s = applyMove(s, 0, 2); // X wins

      expect(checkWinner(s), equals(Player.x));
      expect(s.isComplete, isTrue);
    });

    test('column win detection (O wins left col)', () {
      var s = GameState.initial();
      s = applyMove(s, 0, 1); // X
      s = applyMove(s, 0, 0); // O
      s = applyMove(s, 1, 1); // X
      s = applyMove(s, 1, 0); // O
      s = applyMove(s, 2, 2); // X
      s = applyMove(s, 2, 0); // O wins

      expect(checkWinner(s), equals(Player.o));
      expect(s.isComplete, isTrue);
    });

    test('diagonal win detection (X wins main diagonal)', () {
      var s = GameState.initial();
      s = applyMove(s, 0, 0); // X
      s = applyMove(s, 0, 1); // O
      s = applyMove(s, 1, 1); // X
      s = applyMove(s, 0, 2); // O
      s = applyMove(s, 2, 2); // X wins

      expect(checkWinner(s), equals(Player.x));
      expect(s.isComplete, isTrue);
    });

     // 4. Draw Detection
     test('draw detection (no winner)', () {
      var s = GameState.initial();
      // Draw board: X O X / X O O / O X X
      final moves = [
        [0, 0],
        [0, 1],
        [0, 2],
        [1, 1],
        [1, 0],
        [1, 2],
        [2, 1],
        [2, 0],
        [2, 2],
      ];
      for (final m in moves) {
        s = applyMove(s, m[0], m[1]);
      }

      expect(checkWinner(s), isNull);
      expect(isDraw(s), isTrue);
    });

     // 5. Undo Functionality
     test('undo reverts last move', () {
      var s = GameState.initial();
      s = applyMove(s, 1, 1); // X plays
      s = applyMove(s, 0, 0); // O plays
      expect(s.board[0], Player.o);
      s = undo(s); // revert O's move
      expect(s.board[0], isNull);
      expect(s.current, Player.o); // it's O's turn again
    });

    test('undo multiple steps safely', () {
      var s = GameState.initial();
      s = applyMove(s, 0, 0);
      s = applyMove(s, 1, 1);
      s = applyMove(s, 2, 2);
      expect(s.moveLog.length, 3);
      s = undo(s, steps: 2);
      expect(s.moveLog.length, 1);
      expect(s.isComplete, isFalse);
    });

    // 6. Legal Moves Helper
     test('legalMoves returns only empty cells', () {
      var s = GameState.initial();
      s = applyMove(s, 0, 0);
      s = applyMove(s, 1, 1);
      final moves = legalMoves(s);
      expect(moves.length, 7);
      expect(moves.contains([0, 0]), isFalse);
      expect(moves.contains([1, 1]), isFalse);
    });
  });
  // ---------------------------------------------------------------------------
// HARD AI FORK LOGIC TEST
// ---------------------------------------------------------------------------

group('Hard AI fork logic', () {
  test('Hard AI blocks opponent fork by choosing an edge', () {
    var s = GameState.initial();        // X to move
    s = applyMove(s, 0, 0);            // X -> (0,0)
    s = applyMove(s, 1, 1);            // O -> (1,1)
    s = applyMove(s, 2, 2);            // X -> (2,2)
    expect(s.current, Player.o);       // O to move (AI)
    
    final mv = hardMove(s);
    expect(mv, isNotNull);
    const edges = [
      [0,1], [1,0], [1,2], [2,1],
    ];
    final isEdge = edges.any((e) => e[0] == mv![0] && e[1] == mv[1]);
    expect(isEdge, isTrue, reason: 'Hard AI should choose an edge to block X fork');
  });
});

}
