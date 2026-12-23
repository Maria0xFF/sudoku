class SudokuCell {
  int value;
  final bool isFixed;
  Set<int> notes;

  SudokuCell({
    this.value = 0,
    this.isFixed = false,
    Set<int>? notes,
  }) : notes = notes ?? {};
}