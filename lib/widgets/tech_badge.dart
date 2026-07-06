import 'package:flutter/material.dart';
import 'package:simple_icons/simple_icons.dart';

/// Maps a `Course.language` string to a REAL brand logo (via the
/// simple_icons package — an open-source icon set of official brand
/// marks used specifically for "this project relates to technology X"
/// contexts, not implying endorsement by the brand owner) + its brand
/// color, shown as a circular badge.
///
/// Add new entries here whenever a new language/framework is introduced.
/// If a `SimpleIcons.xxx` name below doesn't autocomplete in your IDE,
/// open the simple_icons package source to find the exact identifier —
/// icon names occasionally change between package versions.
class TechBadgeInfo {
  final IconData icon;
  final Color color;
  final String label;
  const TechBadgeInfo(this.icon, this.color, this.label);
}

final Map<String, TechBadgeInfo> techBadgeMap = {
  'html': TechBadgeInfo(SimpleIcons.html5, SimpleIconColors.html5, 'HTML'),
  'css': TechBadgeInfo(SimpleIcons.css, SimpleIconColors.css, 'CSS'),
  'javascript': TechBadgeInfo(SimpleIcons.javascript, SimpleIconColors.javascript, 'JavaScript'),
  'react': TechBadgeInfo(SimpleIcons.react, SimpleIconColors.react, 'React'),
  // Simple Icons doesn't have a separate "React Native" mark distinct
  // from React's atom logo, so both keys point to the same icon.
  'react_native': TechBadgeInfo(SimpleIcons.react, SimpleIconColors.react, 'React Native'),
  'flutter': TechBadgeInfo(SimpleIcons.flutter, SimpleIconColors.flutter, 'Flutter'),
  'python': TechBadgeInfo(SimpleIcons.python, SimpleIconColors.python, 'Python'),
  'nodejs': TechBadgeInfo(SimpleIcons.nodedotjs, SimpleIconColors.nodedotjs, 'Node.js'),
  // No single-brand mark for a generic "mobile" concept course —
  // keep a plain Material icon for this one.
  'mobile': TechBadgeInfo(Icons.phone_iphone, Color(0xFF6D6DF6), 'Mobile'),
};

/// Circular icon badge — e.g. shown in a course card's corner or next to
/// a course title.
class TechBadge extends StatelessWidget {
  final String language;
  final double size;
  const TechBadge({super.key, required this.language, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final info = techBadgeMap[language];
    if (info == null) return const SizedBox.shrink();
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.22),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF14171D),
        border: Border.all(color: info.color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Icon(info.icon, color: info.color, size: size * 0.5),
    );
  }
}

/// Badge + language name side-by-side — used where there's room to show
/// the label as text too (e.g. course detail header).
class TechBadgeWithLabel extends StatelessWidget {
  final String language;
  const TechBadgeWithLabel({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    final info = techBadgeMap[language];
    if (info == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TechBadge(language: language, size: 32),
        const SizedBox(width: 10),
        Text(
          info.label,
          style: TextStyle(
            color: info.color,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
