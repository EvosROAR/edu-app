import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Subtle pulse placeholder — use while Firestore streams are loading.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius borderRadius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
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
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            color: Color.lerp(
              const Color(0xFF1E222B),
              const Color(0xFF262B36),
              _controller.value,
            ),
          ),
        );
      },
    );
  }
}

class SkeletonTrackList extends StatelessWidget {
  const SkeletonTrackList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (_, __) => Card(
        margin: const EdgeInsets.only(bottom: 14),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const SkeletonBox(width: 56, height: 56, borderRadius: BorderRadius.all(Radius.circular(28))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonBox(height: 16, width: 140),
                    SizedBox(height: 8),
                    SkeletonBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkeletonCourseList extends StatelessWidget {
  const SkeletonCourseList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: const [
                SkeletonBox(width: 40, height: 40, borderRadius: BorderRadius.all(Radius.circular(8))),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 14, width: 160),
                      SizedBox(height: 8),
                      SkeletonBox(height: 10, width: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: SkeletonBox(
            width: 88,
            height: 88,
            borderRadius: BorderRadius.all(Radius.circular(44)),
          ),
        ),
        const SizedBox(height: 16),
        const Center(child: SkeletonBox(height: 18, width: 160)),
        const SizedBox(height: 8),
        const Center(child: SkeletonBox(height: 12, width: 200)),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: const [
                SkeletonBox(width: 52, height: 52, borderRadius: BorderRadius.all(Radius.circular(12))),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 14, width: 120),
                      SizedBox(height: 6),
                      SkeletonBox(height: 10, width: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: SkeletonBox(
                height: 88,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SkeletonBox(
                height: 88,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
