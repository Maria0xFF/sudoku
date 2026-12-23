import '../models/sudoku_puzzle.dart';
import '../models/sudoku_cell.dart';

class GameController {
  late List<List<SudokuCell>> board;

  late List<List<int>> solution;

  late String difficulty;

  int? selectedRow;
  int? selectedCol;

  bool notesMode = false;
  final List<_CellSnapshot> _history = [];

  GameController(SudokuPuzzle puzzle) {
    difficulty = puzzle.difficulty;

    solution = puzzle.solution.map((row) => List<int>.from(row)).toList();

    board = List.generate(9, (row) {
      return List.generate(9, (col) {
        int value = puzzle.puzzle[row][col];

        return SudokuCell(value: value, isFixed: value != 0);
      });
    });
  }

  // Restore a saved game
  GameController.fromSavedData(Map<String, dynamic> data) {
    difficulty = data['difficulty'];

    solution = (data['solution'] as List)
        .map((row) => List<int>.from(row))
        .toList();

    board = (data['board'] as List).map((row) {
      return (row as List).map((cellData) {
        return SudokuCell(
          value: cellData['value'],
          isFixed: cellData['isFixed'],
          notes: Set<int>.from(cellData['notes']),
        );
      }).toList();
    }).toList();

    selectedRow = data['selectedRow'];
    selectedCol = data['selectedCol'];
    notesMode = data['notesMode'] ?? false;
  }

  // Select a cell
  void selectCell(int row, int col) {
    selectedRow = row;
    selectedCol = col;
  }

  // Enable or disable notes mode
  void toggleNotesMode() {
    notesMode = !notesMode;
  }

  // Enter a number
  void enterNumber(int number) {
    if (selectedRow == null || selectedCol == null) return;

    final row = selectedRow!;
    final col = selectedCol!;

    SudokuCell cell = board[row][col];

    if (cell.isFixed) return;

    _saveHistory(row, col);

    if (notesMode) {
      if (cell.notes.contains(number)) {
        cell.notes.remove(number);
      } else {
        cell.notes.add(number);
      }
    } else {
      cell.value = number;
      cell.notes.clear();
    }
  }

  // Erase a cell
  void eraseCell() {
    if (selectedRow == null || selectedCol == null) return;

    final row = selectedRow!;
    final col = selectedCol!;

    SudokuCell cell = board[row][col];

    if (cell.isFixed) return;

    if (cell.value == 0 && cell.notes.isEmpty) return;

    _saveHistory(row, col);

    cell.value = 0;
    cell.notes.clear();
  }

  void undo() {
    if (_history.isEmpty) return;

    final lastMove = _history.removeLast();

    final cell = board[lastMove.row][lastMove.col];

    cell.value = lastMove.value;
    cell.notes = Set<int>.from(lastMove.notes);

    selectedRow = lastMove.row;
    selectedCol = lastMove.col;
  }

  void _saveHistory(int row, int col) {
    final cell = board[row][col];

    _history.add(
      _CellSnapshot(
        row: row,
        col: col,
        value: cell.value,
        notes: Set<int>.from(cell.notes),
      ),
    );
  }

  // Check whether an entered number is correct
  bool isValidMove(int row, int col, int number) {
    // Check row
    for (int c = 0; c < 9; c++) {
      if (c != col && board[row][c].value == number) {
        return false;
      }
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (r != row && board[r][col].value == number) {
        return false;
      }
    }

    // Check 3x3 box
    int startRow = (row ~/ 3) * 3;
    int startCol = (col ~/ 3) * 3;

    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        if ((r != row || c != col) && board[r][c].value == number) {
          return false;
        }
      }
    }

    return true;
  }

  bool revealHint() {
    if (selectedRow == null || selectedCol == null) {
      return false;
    }

    final row = selectedRow!;
    final col = selectedCol!;

    final cell = board[row][col];

    if (cell.isFixed || cell.value == solution[row][col]) {
      return false;
    }

    _saveHistory(row, col);

    cell.value = solution[row][col];
    cell.notes.clear();

    return true;
  }

  // Check whether the game is completed
  bool isCompleted() {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (board[row][col].value != solution[row][col]) {
          return false;
        }
      }
    }

    return true;
  }
}

class _CellSnapshot {
  final int row;
  final int col;
  final int value;
  final Set<int> notes;

  _CellSnapshot({
    required this.row,
    required this.col,
    required this.value,
    required this.notes,
  });
}
