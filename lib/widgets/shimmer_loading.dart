import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../config/app_colors.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.darkCard,
      highlightColor: const Color(0xFF3A3A3A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const ShimmerBox(width: 120, height: 16, borderRadius: 4),
          const SizedBox(height: 8),
          const ShimmerBox(width: 200, height: 28, borderRadius: 4),
          const SizedBox(height: 20),
          const ShimmerBox(
            width: double.infinity,
            height: 160,
            borderRadius: 16,
          ),
          const SizedBox(height: 24),
          const ShimmerBox(width: 160, height: 20, borderRadius: 4),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              itemBuilder: (_, __) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBox(width: 150, height: 150, borderRadius: 12),
                    SizedBox(height: 8),
                    ShimmerBox(width: 120, height: 12, borderRadius: 4),
                    SizedBox(height: 4),
                    ShimmerBox(width: 80, height: 10, borderRadius: 4),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const ShimmerBox(width: 140, height: 20, borderRadius: 4),
          const SizedBox(height: 12),
          ...List.generate(
            5,
                (_) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: const [
                  ShimmerBox(width: 52, height: 52, borderRadius: 8),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(
                          width: double.infinity,
                          height: 14,
                          borderRadius: 4,
                        ),
                        SizedBox(height: 6),
                        ShimmerBox(width: 120, height: 11, borderRadius: 4),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  ShimmerBox(width: 36, height: 11, borderRadius: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SongListShimmer extends StatelessWidget {
  final int count;
  const SongListShimmer({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: count,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: const [
            ShimmerBox(width: 52, height: 52, borderRadius: 8),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(
                    width: double.infinity,
                    height: 14,
                    borderRadius: 4,
                  ),
                  SizedBox(height: 6),
                  ShimmerBox(width: 100, height: 11, borderRadius: 4),
                ],
              ),
            ),
            SizedBox(width: 12),
            ShimmerBox(width: 36, height: 11, borderRadius: 4),
          ],
        ),
      ),
    );
  }
}