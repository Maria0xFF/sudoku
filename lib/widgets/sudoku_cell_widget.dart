import 'package:flutter/material.dart';

import '../models/sudoku_cell.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_dimensions.dart';

class SudokuCellWidget extends StatelessWidget {
  final SudokuCell cell;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSameNumber;
  final bool isHighlighted;

  const SudokuCellWidget({
    super.key,
    required this.cell,
    required this.isSelected,
    required this.onTap,
    required this.isSameNumber,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.black
              : isSameNumber
              ? const Color.fromARGB(255, 188, 210, 245)
              : isHighlighted
              ? const Color(0xFFD9D9D9)
              : AppColors.white,
          border: Border.all(color: AppColors.black, width: 0.7),
        ),
        child: Center(
          child: cell.value == 0
              ? _buildNotes(context)
              : Text(
                  '${cell.value}',
                  style: TextStyle(
                    fontSize: AppDimensions.fontSize(context, 22),
                    fontWeight: FontWeight.w400,
                    color: isSelected
                        ? AppColors.white
                        : cell.isFixed
                        ? AppColors.black
                        : const Color.fromARGB(255, 39, 98, 193),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildNotes(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: GridView.count(
        crossAxisCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: List.generate(9, (index) {
          final number = index + 1;

          return Center(
            child: Text(
              cell.notes.contains(number) ? '$number' : '',
              style: TextStyle(
                fontSize: AppDimensions.fontSize(context, 11),
                fontWeight: FontWeight.w800,
                color: isSelected ? AppColors.white : AppColors.black,
              ),
            ),
          );
        }),
      ),
    );
  }
}
