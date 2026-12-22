import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../models/reading_mode.dart';
import '../theme/app_theme.dart';

class VerseTile extends StatelessWidget {
  final BibleVerse verse;
  final ReadingMode mode;
  final double fontSize;
  final bool isBookmarked;
  final bool isFavorite;
  final bool isHighlighted;
  final VoidCallback onTap;

  const VerseTile({
    super.key,
    required this.verse,
    required this.mode,
    required this.fontSize,
    required this.isBookmarked,
    required this.isFavorite,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final romanColor = isDark ? AppColors.darkMuted : AppColors.inkMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.gold.withValues(alpha: isDark ? 0.16 : 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isHighlighted
              ? Border.all(color: AppColors.gold.withValues(alpha: 0.45))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  Text(
                    '${verse.verse}',
                    style: TextStyle(
                      fontSize: fontSize * 0.72,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                  if (isFavorite)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.favorite, size: 13, color: Colors.redAccent),
                    )
                  else if (isBookmarked)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.bookmark, size: 13, color: AppColors.gold),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (mode == ReadingMode.teluguOnly || mode == ReadingMode.both)
                    Text(
                      verse.teluguText,
                      style: TextStyle(
                        fontSize: fontSize,
                        height: 1.65,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  if (mode == ReadingMode.both) const SizedBox(height: 6),
                  if (mode == ReadingMode.romanTeluguOnly ||
                      mode == ReadingMode.both)
                    Text(
                      verse.romanText,
                      style: TextStyle(
                        fontSize: mode == ReadingMode.both
                            ? fontSize * 0.86
                            : fontSize * 0.94,
                        height: 1.5,
                        color: mode == ReadingMode.both ? romanColor : null,
                        fontStyle: mode == ReadingMode.both
                            ? FontStyle.normal
                            : FontStyle.normal,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
