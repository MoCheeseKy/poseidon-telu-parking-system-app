import 'package:flutter/material.dart';
import 'package:poseidon/core/constants/app_colors.dart';

/// Smooth animated shimmer skeleton block for seamless loading states.
class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = (_controller.value * 2.0) - 1.0;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 1.0, 0),
              end: Alignment(slide + 1.0, 0),
              colors: const [
                Color(0xFFECEFF4),
                Color(0xFFF8F9FB),
                Color(0xFFECEFF4),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton placeholder matching [ReportCardItem]'s exact card layout.
class ReportListSkeleton extends StatelessWidget {
  final int itemCount;

  const ReportListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < itemCount; i++) ...[
          if (i > 0) const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18.0),
              border: Border.all(color: AppColors.subtleCardBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 108.0, height: 24.0, borderRadius: 10.0),
                    ShimmerBox(width: 96.0, height: 14.0, borderRadius: 6.0),
                  ],
                ),
                SizedBox(height: 12.0),
                ShimmerBox(
                  width: double.infinity,
                  height: 17.0,
                  borderRadius: 6.0,
                ),
                SizedBox(height: 8.0),
                ShimmerBox(width: 240.0, height: 13.0, borderRadius: 6.0),
                SizedBox(height: 14.0),
                Divider(height: 1.0, color: Color(0xFFF0F2F5)),
                SizedBox(height: 11.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBox(width: 140.0, height: 13.0, borderRadius: 6.0),
                    ShimmerBox(width: 52.0, height: 13.0, borderRadius: 6.0),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Skeleton placeholder matching [ActivityScreen] metric cards & bar chart.
class ActivityAnalyticsSkeleton extends StatelessWidget {
  const ActivityAnalyticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: 12.0),
          Container(
            padding: const EdgeInsets.all(18.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18.0),
              border: Border.all(color: AppColors.subtleCardBorder),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 120.0, height: 14.0, borderRadius: 6.0),
                      SizedBox(height: 10.0),
                      ShimmerBox(width: 84.0, height: 26.0, borderRadius: 8.0),
                      SizedBox(height: 8.0),
                      ShimmerBox(width: 160.0, height: 12.0, borderRadius: 6.0),
                    ],
                  ),
                ),
                ShimmerBox(width: 46.0, height: 46.0, borderRadius: 14.0),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16.0),
        Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.0),
            border: Border.all(color: AppColors.subtleCardBorder),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 180.0, height: 18.0, borderRadius: 6.0),
              SizedBox(height: 8.0),
              ShimmerBox(width: 140.0, height: 13.0, borderRadius: 6.0),
              SizedBox(height: 22.0),
              ShimmerBox(
                width: double.infinity,
                height: 160.0,
                borderRadius: 12.0,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Skeleton placeholder matching [ParkingItemTile] rows in Home sheet.
class ParkingListSkeleton extends StatelessWidget {
  final int itemCount;

  const ParkingListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < itemCount; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 13.0,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.subtleCardBorder),
            ),
            child: const Row(
              children: [
                ShimmerBox(width: 40.0, height: 40.0, borderRadius: 12.0),
                SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 150.0, height: 15.0, borderRadius: 6.0),
                      SizedBox(height: 6.0),
                      ShimmerBox(width: 110.0, height: 12.0, borderRadius: 6.0),
                    ],
                  ),
                ),
                ShimmerBox(width: 58.0, height: 26.0, borderRadius: 10.0),
              ],
            ),
          ),
      ],
    );
  }
}
