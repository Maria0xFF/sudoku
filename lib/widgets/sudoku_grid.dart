import 'package:flutter/material.dart';

import '../logic/game_controller.dart';
import '../core/constants/app_colors.dart';
import 'sudoku_cell_widget.dart';
import '../core/constants/app_dimensions.dart';

class SudokuGrid extends StatelessWidget {
  final GameController controller;
  final VoidCallback onCellSelected;

  const SudokuGrid({
    super.key,
    required this.controller,
    required this.onCellSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.black,
            width: AppDimensions.elementSize(context, 3),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(
                AppDimensions.elementSize(context, 6),
                AppDimensions.elementSize(context, 6),
              ),
            ),
          ],
        ),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 9,
          ),
          itemCount: 81,
          itemBuilder: (context, index) {
            final row = index ~/ 9;
            final col = index % 9;

            final isSelected =
                controller.selectedRow == row && controller.selectedCol == col;

            final selectedRow = controller.selectedRow;
            final selectedCol = controller.selectedCol;

            final isHighlighted =
                selectedRow != null &&
                selectedCol != null &&
                (selectedRow == row ||
                    selectedCol == col ||
                    (selectedRow ~/ 3 == row ~/ 3 &&
                        selectedCol ~/ 3 == col ~/ 3));

            final selectedValue =
                controller.selectedRow != null && controller.selectedCol != null
                ? controller
                      .board[controller.selectedRow!][controller.selectedCol!]
                      .value
                : 0;

            final isSameNumber =
                selectedValue != 0 &&
                controller.board[row][col].value == selectedValue;

            return Container(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: AppColors.black,
                    width: AppDimensions.elementSize(
                      context,
                      col == 2 || col == 5 ? 3 : 0.7,
                    ),
                  ),
                  bottom: BorderSide(
                    color: AppColors.black,
                    width: AppDimensions.elementSize(
                      context,
                      row == 2 || row == 5 ? 3 : 0.7,
                    ),
                  ),
                ),
              ),
              child: SudokuCellWidget(
                cell: controller.board[row][col],
                isSelected: isSelected,
                isSameNumber: isSameNumber,
                isHighlighted: isHighlighted,
                onTap: () {
                  controller.selectCell(row, col);
                  onCellSelected();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
