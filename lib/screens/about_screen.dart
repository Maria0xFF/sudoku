import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_dimensions.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'ABOUT',
          style: TextStyle(
            fontSize: AppDimensions.fontSize(context, 22),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.pagePadding(context),
                25,
                AppDimensions.pagePadding(context),
                35,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // EDITORIAL HEADER
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SUDOKU / INFORMATION',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          color: AppColors.black,
                        ),
                      ),
                      Text(
                        '2026',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'ABOUT',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(
                        context,
                        MediaQuery.sizeOf(context).width < 300 ? 48 : 66,
                      ),
                      height: 0.95,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -5,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'THE GAME & ITS DESIGN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // THE GAME
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 105,
                        child: Text(
                          'THE\nGAME',
                          style: TextStyle(
                            fontSize: 21,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Sudoku is a logic-based number puzzle built around '
                          'a simple set of rules and a structured grid. '
                          'It offers a focused puzzle-solving experience '
                          'where accuracy and logical reasoning matter more than speed.',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.8,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  Container(
                    height: 2,
                    width: double.infinity,
                    color: AppColors.black,
                  ),

                  const SizedBox(height: 30),

                  // DESIGN IDENTITY
                  const Text(
                    'DESIGN IDENTITY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'NEO',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(
                        context,
                        MediaQuery.sizeOf(context).width < 300 ? 48 : 68,
                      ),
                      height: 0.85,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -4,
                      color: AppColors.black,
                    ),
                  ),

                  Text(
                    'BRUTALISM.',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSize(
                        context,
                        MediaQuery.sizeOf(context).width < 300 ? 38 : 43,
                      ),
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.5,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'A bold and minimal visual style built around strong '
                    'black borders, high contrast, sharp shadows, and a '
                    'clean monochrome palette.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.8,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // DESIGN FEATURES GRID
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: MediaQuery.sizeOf(context).width < 300
                        ? 2.2
                        : 2.5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: const [
                      _FeatureItem(number: '01', title: 'BLACK & WHITE'),
                      _FeatureItem(number: '02', title: 'BOLD BORDERS'),
                      _FeatureItem(number: '03', title: 'HARD SHADOWS'),
                      _FeatureItem(number: '04', title: 'MINIMAL UI'),
                    ],
                  ),

                  const SizedBox(height: 35),

                  Container(
                    height: 2,
                    width: double.infinity,
                    color: AppColors.black,
                  ),

                  const SizedBox(height: 20),

                  // VERSION FOOTER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'APPLICATION',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: AppColors.black,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'VERSION',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '1.0.0',
                        style: TextStyle(
                          fontSize: MediaQuery.sizeOf(context).width < 300 ? 17 : 25,
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String number;
  final String title;

  const _FeatureItem({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.spacing(context, 8),
        vertical: AppDimensions.spacing(context, 6),
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
