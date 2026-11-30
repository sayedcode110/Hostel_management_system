import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class HeroStat {
  final String value;
  final String label;
  const HeroStat(this.value, this.label);
}

/// Dark-green gradient banner used at the top of every page.
class HeroBanner extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<HeroStat> stats;
  final Widget? trailing;

  const HeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.stats = const [],
    this.trailing,
  });

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'GOOD MORNING';
    if (h < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  static String dateLabel() {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final n = DateTime.now();
    final hh = n.hour.toString().padLeft(2, '0');
    final mm = n.minute.toString().padLeft(2, '0');
    return '${days[n.weekday - 1]}, ${n.day} ${months[n.month - 1]} ${n.year}  ·  $hh:$mm';
  }

  /// Small glass pill with a green dot (used for the date).
  static Widget datePill() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    decoration: _glass(14),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: Color(0xFF4ADE80),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          dateLabel(),
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ],
    ),
  );

  static BoxDecoration _glass(double r) => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(r),
    border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
  );

  Widget _statTile(HeroStat s) {
    return Container(
      width: 108,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
      decoration: _glass(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              s.value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.label.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: const TextStyle(
            color: AppColors.gold,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ],
    );

    final right = <Widget>[
      if (trailing != null) trailing!,
      for (final s in stats) _statTile(s),
    ];

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: AppDecor.hero(),
      child: Stack(
        children: [
          AppDecor.heroDecor(),
          Padding(
            padding: const EdgeInsets.all(30),
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > 760;
                if (right.isEmpty) return text;
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 20),
                      Wrap(spacing: 14, runSpacing: 14, children: right),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: 20),
                    Wrap(spacing: 14, runSpacing: 14, children: right),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
