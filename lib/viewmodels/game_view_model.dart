// Student Name : Mohamed Ruzaik
// Student ID   : 10686380

import 'package:flutter/foundation.dart';
import 'package:tic_tac_toe/models/game_models.dart';
import 'package:tic_tac_toe/models/game_logic.dart' as domain;

class GameViewModel extends ChangeNotifier {
  GameState _state;

  GameViewModel({Player starting = Player.x})
      : _state = GameState.initial(starting: starting);

  GameState get state => _state;

  bool isMoveValid(int r, int c) => domain.isValidMove(_state, r, c);

  void makeMove(int r, int c) {
    final next = domain.applyMove(_state, r, c);
    if (!identical(next, _state)) {
      _state = next;
      notifyListeners();
    }
  }

  Player? get winner => domain.checkWinner(_state);
  bool get isDrawn => domain.isDraw(_state);

  void reset(Player starting) {
    _state = GameState.initial(starting: starting);
    notifyListeners();
  }
}
