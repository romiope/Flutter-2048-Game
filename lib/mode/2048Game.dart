import 'dart:math';

import 'package:flutter/material.dart';

class Game2048Widget extends StatefulWidget {
  @override
  Game2048Table createState() => Game2048Table();
}

class Game2048Table extends State<Game2048Widget> {
  static const _fieldSize = 4;
  static const _minSwipeDistance = 30.0;
  static final _random = Random();

  late List<List<int>> _table;
  bool _isGameEnded = false;
  double _dragDeltaX = 0;
  double _dragDeltaY = 0;

  @override
  void initState() {
    super.initState();
    _table = List.generate(
      _fieldSize,
      (_) => List.generate(_fieldSize, (_) => 0),
    );
    _spawnTile();
    _spawnTile();
  }

  List<List<int>> _rotateLeft(List<List<int>> input) {
    final width = input[0].length;
    final height = input.length;
    return List.generate(
      width,
      (col) => List.generate(height, (row) => input[row][width - 1 - col]),
    );
  }

  List<List<int>> _rotateRight(List<List<int>> input) =>
      _rotateLeft(_rotateLeft(_rotateLeft(input)));

  List<List<int>> _emptyPlaces() {
    final places = <List<int>>[];
    for (var i = 0; i < _table.length; i++) {
      for (var j = 0; j < _table[i].length; j++) {
        if (_table[i][j] == 0) {
          places.add([i, j]);
        }
      }
    }
    return places;
  }

  void _spawnTile() {
    final places = _emptyPlaces();
    if (places.isEmpty) return;

    final place = places[_random.nextInt(places.length)];
    _table[place[0]][place[1]] = _random.nextDouble() < 0.9 ? 2 : 4;
  }

  /// Returns true if any tiles moved or merged.
  bool _swipeLeft() {
    var changed = false;

    // Collapse zeros to the left
    for (var i = 0; i < _table.length; i++) {
      for (var j = 0; j + 1 < _table[i].length; j++) {
        while (_table[i][j] == 0 &&
            _table[i].getRange(j, _table[i].length).any((e) => e != 0)) {
          _table[i][j] = _table[i][j + 1];
          _table[i].removeAt(j + 1);
          _table[i].add(0);
          changed = true;
        }
      }
    }

    // Merge adjacent equal tiles
    for (var i = 0; i < _table.length; i++) {
      for (var j = 0; j + 1 < _table[i].length; j++) {
        if (_table[i][j] == _table[i][j + 1] && _table[i][j] != 0) {
          _table[i][j] *= 2;
          _table[i].removeAt(j + 1);
          _table[i].add(0);
          changed = true;
        }
      }
    }

    // Collapse again after merges (e.g. 4-2-2-2 → 4-4-2-0)
    for (var i = 0; i < _table.length; i++) {
      for (var j = 0; j + 1 < _table[i].length; j++) {
        while (_table[i][j] == 0 &&
            _table[i].getRange(j, _table[i].length).any((e) => e != 0)) {
          _table[i][j] = _table[i][j + 1];
          _table[i].removeAt(j + 1);
          _table[i].add(0);
          changed = true;
        }
      }
    }

    return changed;
  }

  void _handleSwipeLeft() {
    if (_swipeLeft()) {
      _spawnTile();
      _checkGameOver();
    }
  }

  void _handleSwipeRight() {
    _table = _rotateLeft(_rotateLeft(_table));
    if (_swipeLeft()) {
      _table = _rotateRight(_rotateRight(_table));
      _spawnTile();
      _checkGameOver();
    } else {
      _table = _rotateRight(_rotateRight(_table));
    }
  }

  void _handleSwipeDown() {
    _table = _rotateRight(_table);
    if (_swipeLeft()) {
      _table = _rotateLeft(_table);
      _spawnTile();
      _checkGameOver();
    } else {
      _table = _rotateLeft(_table);
    }
  }

  void _handleSwipeUp() {
    _table = _rotateLeft(_table);
    if (_swipeLeft()) {
      _table = _rotateRight(_table);
      _spawnTile();
      _checkGameOver();
    } else {
      _table = _rotateRight(_table);
    }
  }

  bool _canMove() {
    if (_emptyPlaces().isNotEmpty) return true;

    for (var i = 0; i < _table.length; i++) {
      for (var j = 0; j < _table[i].length; j++) {
        final cell = _table[i][j];
        if (cell == 0) continue;
        if (j + 1 < _table[i].length && _table[i][j + 1] == cell) return true;
        if (i + 1 < _table.length && _table[i + 1][j] == cell) return true;
      }
    }
    return false;
  }

  void _checkGameOver() {
    if (!_canMove()) {
      _isGameEnded = true;
    }
  }

  void _reset() {
    setState(() {
      _isGameEnded = false;
      _table = List.generate(
        _fieldSize,
        (_) => List.generate(_fieldSize, (_) => 0),
      );
      _spawnTile();
      _spawnTile();
    });
  }

  void _onSwipeDetected() {
    if (_isGameEnded) return;
    if (_dragDeltaX.abs() < _minSwipeDistance &&
        _dragDeltaY.abs() < _minSwipeDistance) {
      return;
    }

    setState(() {
      if (_dragDeltaX.abs() > _dragDeltaY.abs()) {
        if (_dragDeltaX < 0) {
          _handleSwipeLeft();
        } else {
          _handleSwipeRight();
        }
      } else {
        if (_dragDeltaY < 0) {
          _handleSwipeUp();
        } else {
          _handleSwipeDown();
        }
      }
    });
  }

  static Color _cellColor(int value) {
    const colors = {
      0: Color(0xFFE0E0E0),
      2: Color(0xFF81C784),
      4: Color(0xFF66BB6A),
      8: Color(0xFF26A69A),
      16: Color(0xFF00897B),
      32: Color(0xFF00695C),
      64: Color(0xFFE57373),
      128: Color(0xFFFDD835),
      256: Color(0xFFEF5350),
      512: Color(0xFFE53935),
      1024: Color(0xFFC62828),
      2048: Color(0xFFFF5252),
    };
    return colors[value] ?? const Color(0xFF424242);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onPanStart: (_) {
          _dragDeltaX = 0;
          _dragDeltaY = 0;
        },
        onPanUpdate: (details) {
          _dragDeltaX += details.delta.dx;
          _dragDeltaY += details.delta.dy;
        },
        onPanEnd: (_) => _onSwipeDetected(),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.brown.shade200,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Table(
                  children: _table
                      .map((row) => TableRow(
                            children: row
                                .map((cell) => _buildCell(cell))
                                .toList(),
                          ))
                      .toList(),
                ),
              ),
              AnimatedOpacity(
                opacity: _isGameEnded ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Game Over',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _reset,
        backgroundColor: Colors.green.shade600,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildCell(int value) {
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: _cellColor(value),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          if (value > 0)
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      alignment: Alignment.center,
      constraints: const BoxConstraints(
        minWidth: 52,
        minHeight: 52,
      ),
      child: Text(
        value != 0 ? '$value' : '',
        style: TextStyle(
          fontSize: value > 64 ? 18 : 22,
          color: value >= 8 ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
