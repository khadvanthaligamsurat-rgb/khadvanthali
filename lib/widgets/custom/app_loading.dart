import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';

class AppLoading extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const AppLoading({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.clrSand100,
      highlightColor: context.clrCream,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.clrSand100,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  static Widget card(BuildContext context, {double height = 150}) {
    return Shimmer.fromColors(
      baseColor: context.clrSand100,
      highlightColor: context.clrCream,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        height: height,
        decoration: BoxDecoration(
          color: context.clrSand100,
          borderRadius: AppRadii.cardLarge,
        ),
      ),
    );
  }

  static Widget list({int count = 5}) {
    return ListView.builder(
      itemCount: count,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          children: [
            const AppLoading(width: 50, height: 50, borderRadius: 25),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppLoading(width: 150, height: 16),
                  SizedBox(height: 8),
                  AppLoading(width: double.infinity, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget circular({double size = 40, Color? color}) {
    return Center(
      child: SizedBox(
        width: size, height: size,
        child: CircularProgressIndicator(
          color: color ?? AppColors.saffron500,
          strokeWidth: 2.5,
        ),
      ),
    );
  }
}
