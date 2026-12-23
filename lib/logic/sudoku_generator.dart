import 'dart:math';

import '../models/sudoku_puzzle.dart';

class SudokuGenerator {
  final Random random = Random();

  // Generate a new puzzle
  SudokuPuzzle generate(String difficulty) {
    final solution = List.generate(9, (_) => List<int>.filled(9, 0));

    _fillBoard(solution);

    final puzzle = solution.map((row) => List<int>.from(row)).toList();

    _removeNumbers(puzzle, difficulty);

    return SudokuPuzzle(
      puzzle: puzzle,
      solution: solution,
      difficulty: difficulty,
    );
  }

  // Fill the board with a valid solution
  bool _fillBoard(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) {
          final numbers = List.generate(9, (i) => i + 1);
          numbers.shuffle(random);

          for (final number in numbers) {
            if (_isValid(board, row, col, number)) {
              board[row][col] = number;

              if (_fillBoard(board)) {
                return true;
              }

              board[row][col] = 0;
            }
          }

          return false;
        }
      }
    }

    return true;
  }

  // Check if a number can be placed
  bool _isValid(List<List<int>> board, int row, int col, int number) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == number || board[i][col] == number) {
        return false;
      }
    }

    final startRow = (row ~/ 3) * 3;
    final startCol = (col ~/ 3) * 3;

    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        if (board[r][c] == number) {
          return false;
        }
      }
    }

    return true;
  }

  // Remove numbers according to difficulty
  void _removeNumbers(List<List<int>> board, String difficulty) {
    int targetClues;

    switch (difficulty.toUpperCase()) {
      case 'EASY':
        targetClues = 42;
        break;

      case 'MEDIUM':
        targetClues = 36;
        break;

      case 'HARD':
        targetClues = 30;
        break;

      case 'EXPERT':
        targetClues = 27;
        break;

      default:
        targetClues = 36;
    }

    final positions = List.generate(81, (index) => index);

    positions.shuffle(random);

    int remaining = 81;

    for (final position in positions) {
      if (remaining <= targetClues) {
        break;
      }

      final row = position ~/ 9;
      final col = position % 9;

      final backup = board[row][col];

      board[row][col] = 0;

      // Keep the removal only if the puzzle
      // still has exactly one solution.
      if (_countSolutions(board, 2) == 1) {
        remaining--;
      } else {
        board[row][col] = backup;
      }
    }
  }

  // Count solutions (stop when reaching the limit)
  int _countSolutions(List<List<int>> board, int limit) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) {
          int count = 0;

          for (int number = 1; number <= 9; number++) {
            if (_isValid(board, row, col, number)) {
              board[row][col] = number;

              count += _countSolutions(board, limit - count);

              board[row][col] = 0;

              if (count >= limit) {
                return count;
              }
            }
          }

          return count;
        }
      }
    }

    return 1;
  }
}
