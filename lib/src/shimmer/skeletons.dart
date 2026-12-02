import 'package:flutter/material.dart';

/// A solid placeholder shape. Put it inside a [Shimmer] (StateView does that
/// for you).
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  const ShimmerBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 8,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton for list screens (avatar + two text lines per row).
class ShimmerList extends StatelessWidget {
  final int itemCount;
  final bool hasAvatar;
  final EdgeInsetsGeometry padding;

  const ShimmerList({
    super.key,
    this.itemCount = 8,
    this.hasAvatar = true,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, __) => Row(
        children: [
          if (hasAvatar) ...[
            const ShimmerBox(width: 52, height: 52, circle: true),
            const SizedBox(width: 14),
          ],
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 14),
                SizedBox(height: 10),
                ShimmerBox(width: 160, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton for grid / product screens.
class ShimmerGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;
  final double childAspectRatio;
  final EdgeInsetsGeometry padding;

  const ShimmerGrid({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.78,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemBuilder: (_, __) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: ShimmerBox(width: double.infinity, height: null, radius: 14)),
          SizedBox(height: 10),
          ShimmerBox(width: double.infinity, height: 13),
          SizedBox(height: 8),
          ShimmerBox(width: 70, height: 12),
        ],
      ),
    );
  }
}

/// A line of "text".
class ShimmerLine extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const ShimmerLine({
    super.key,
    this.width = double.infinity,
    this.height = 12,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) =>
      ShimmerBox(width: width, height: height, radius: radius);
}

/// A round placeholder (avatar, icon).
class ShimmerCircle extends StatelessWidget {
  final double size;
  const ShimmerCircle({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) =>
      ShimmerBox(width: size, height: size, circle: true);
}

/// Skeleton for feed screens: big image + two lines per card.
class ShimmerCardList extends StatelessWidget {
  final int itemCount;
  final double imageHeight;
  final EdgeInsetsGeometry padding;

  const ShimmerCardList({
    super.key,
    this.itemCount = 3,
    this.imageHeight = 150,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 20),
      itemBuilder: (_, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: double.infinity, height: imageHeight, radius: 14),
          const SizedBox(height: 10),
          const ShimmerLine(height: 14),
          const SizedBox(height: 8),
          const ShimmerLine(width: 180),
        ],
      ),
    );
  }
}

/// Skeleton for a profile screen: avatar, name, lines.
class ShimmerProfile extends StatelessWidget {
  const ShimmerProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          ShimmerCircle(size: 84),
          SizedBox(height: 16),
          ShimmerLine(width: 160, height: 16),
          SizedBox(height: 10),
          ShimmerLine(width: 110),
          SizedBox(height: 28),
          ShimmerLine(),
          SizedBox(height: 10),
          ShimmerLine(),
          SizedBox(height: 10),
          ShimmerLine(width: 220),
        ],
      ),
    );
  }
}

/// Skeleton for an article: title, image, paragraphs.
class ShimmerArticle extends StatelessWidget {
  const ShimmerArticle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerLine(height: 20),
          SizedBox(height: 8),
          ShimmerLine(width: 220, height: 20),
          SizedBox(height: 16),
          ShimmerBox(width: double.infinity, height: 170, radius: 14),
          SizedBox(height: 16),
          ShimmerLine(),
          SizedBox(height: 8),
          ShimmerLine(),
          SizedBox(height: 8),
          ShimmerLine(),
          SizedBox(height: 8),
          ShimmerLine(width: 160),
        ],
      ),
    );
  }
}

/// Skeleton for a chat: bubbles on the left and right.
class ShimmerChat extends StatelessWidget {
  final int itemCount;
  const ShimmerChat({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final mine = i.isOdd;
        return Row(
          mainAxisAlignment:
              mine ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!mine) ...[const ShimmerCircle(size: 32), const SizedBox(width: 8)],
            ShimmerBox(width: 120.0 + (i % 3) * 40, height: 38, radius: 18),
          ],
        );
      },
    );
  }
}
