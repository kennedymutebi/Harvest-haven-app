import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primaryDark),
    );
  }
}