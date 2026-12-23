class SudokuSolver {
  List<List<int>>? solve(List<List<int>> puzzle) {
    final board = puzzle.map((row) => List<int>.from(row)).toList();

    if (_solveBoard(board)) {
      return board;
    }

    return null;
  }

  bool _solveBoard(List<List<int>> board) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col] == 0) {
          for (int number = 1; number <= 9; number++) {
            if (_isValid(board, row, col, number)) {
              board[row][col] = number;

              if (_solveBoard(board)) {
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

  bool _isValid(List<List<int>> board, int row, int col, int number) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == number || board[i][col] == number) {
        return false;
      }
    }

    int startRow = (row ~/ 3) * 3;
    int startCol = (col ~/ 3) * 3;

    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        if (board[r][c] == number) {
          return false;
        }
      }
    }

    return true;
  }
}
