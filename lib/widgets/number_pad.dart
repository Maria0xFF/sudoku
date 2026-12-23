import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class NumberPad extends StatelessWidget {
  final Function(int) onNumberSelected;

  const NumberPad({super.key, required this.onNumberSelected});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 9,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.85,
      children: List.generate(9, (index) {
        final number = index + 1;

        return GestureDetector(
          onTap: () => onNumberSelected(number),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.black, width: 2),
              boxShadow: const [
                BoxShadow(color: AppColors.black, offset: Offset(2, 2)),
              ],
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
