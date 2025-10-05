// Student Name : Mohamed Ruzaik
// Student ID   : 10686380

import 'dart:math';
import 'package:tic_tac_toe/models/game_logic.dart';
import 'package:tic_tac_toe/models/game_models.dart';

final _rng = Random();

// Easy: Random legal move
List<int>? easyMove(GameState s) {
  final moves = legalMoves(s);
  if (moves.isEmpty) return null;
  return moves[_rng.nextInt(moves.length)];
}

// Medium: Alternates between random and strategic (win/block/center/corner/random)
class MediumBrain {
  bool _lastRandom = false;

  List<int>? move(GameState s) {
    _lastRandom = !_lastRandom;
    return _lastRandom ? easyMove(s) : _greedyMove(s);
  }

  List<int>? _greedyMove(GameState s) {
    final me = s.current;

    // 1. Win now
    for (final m in legalMoves(s)) {
      final next = applyMove(s, m[0], m[1]);
      if (checkWinner(next) == me) return m;
    }
    // 2. Block opponent win
    for (final m in legalMoves(s)) {
      final next = applyMove(s.copyWith(current: s.nextPlayer), m[0], m[1]);
      if (checkWinner(next) == s.nextPlayer) return m;
    }
    // 3. Center
    if (s.board[4] == null) return [1, 1];
    // 4. Any corner
    const corners = [0, 2, 6, 8];
    for (final i in corners) {
      if (s.board[i] == null) return [i ~/ 3, i % 3];
    }
    // 5. Random
    return easyMove(s);
  }
}

final medium = MediumBrain();

// HARD: follows strategy(win > block > create fork > block fork > center > opposite-corner > corner > random)
List<int>? hardMove(GameState s) => _smartMove(s);

//Helpers for Hard AI
bool _isFork(GameState s, int r, int c, Player p) {
  if (s.board[r * 3 + c] != null) return false;
  final placed = applyMove(s, r, c); // place p at (r,c)
  int threats = 0;
  final probe = placed.copyWith(current: p);
  for (final mv in legalMoves(probe)) {
    final next = applyMove(probe, mv[0], mv[1]);
    if (checkWinner(next) == p) {
      threats++;
      if (threats >= 2) return true;
    }
  }
  return false;
}


bool _opponentHasForkAfter(GameState afterOurMove, Player opp) {
  final oppTurn = afterOurMove.copyWith(current: opp);
  for (final mv in legalMoves(oppTurn)) {
    if (_isFork(oppTurn, mv[0], mv[1], opp)) return true;
  }
  return false;
}

List<int>? _smartMove(GameState s) {
  final me = s.current;
  final opp = s.nextPlayer;

  // 1. Win now
  for (final m in legalMoves(s)) {
    final next = applyMove(s, m[0], m[1]);
    if (checkWinner(next) == me) return m;
  }

  // 2. Block opponent win
  for (final m in legalMoves(s)) {
    final next = applyMove(s.copyWith(current: opp), m[0], m[1]);
    if (checkWinner(next) == opp) return m;
  }

  // SPECIAL-CASE: If we have center and opponent holds opposite corners. we must take an edge to avoid getting forked.
  final oppOppCorners =
      (s.board[0] == opp && s.board[8] == opp) ||
      (s.board[2] == opp && s.board[6] == opp);
  if (s.board[4] == me && oppOppCorners) {
    const edges = [
      [0, 1],
      [1, 0],
      [1, 2],
      [2, 1],
    ];
    for (final e in edges) {
      if (s.board[e[0] * 3 + e[1]] == null) return e;
    }
  }

  // 3. Create a fork
  for (final m in legalMoves(s)) {
    if (_isFork(s, m[0], m[1], me)) return m;
  }

  // 4. Block opponent fork (prefer responses that leave no opponent fork)
  final safeResponses = <List<int>>[];
  for (final m in legalMoves(s)) {
    final after = applyMove(s, m[0], m[1]);
    if (!_opponentHasForkAfter(after, opp)) safeResponses.add(m);
  }
  if (safeResponses.isNotEmpty) return safeResponses.first;

  // 5. Center
  if (s.board[4] == null) return [1, 1];

  // 6. Opposite corner
  const corners = [
    [0, 0],
    [0, 2],
    [2, 0],
    [2, 2],
  ];
  for (final c in corners) {
    final r = c[0], cc = c[1];
    final orr = 2 - r, occ = 2 - cc;
    if (s.board[r * 3 + cc] == opp && s.board[orr * 3 + occ] == null) {
      return [orr, occ];
    }
  }


  // 7. Any corner
  for (final c in corners) {
    final r = c[0], cc = c[1];
    if (s.board[r * 3 + cc] == null) return [r, cc];
  }

  // 8. Random fallback
  return easyMove(s);
}
