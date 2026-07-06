import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

/// Section: the search results summary shown above the products list while a
/// search is active.
///
/// Left: `Results Of "<query>"` with the query highlighted in green.
/// Right: `<count> Found` — the count is green when there are matches and
/// neutral when nothing was found, while "Found" always stays green.
class SearchResultsHeader extends StatelessWidget {
  const SearchResultsHeader({
    super.key,
    required this.query,
    required this.count,
  });

  final String query;
  final int count;

  @override
  Widget build(BuildContext context) {
    final bool hasResults = count > 0;

    return Row(
      children: [
        Expanded(
          child: RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.neutral1200,
              ),
              children: [
                TextSpan(text: context.translate.searchResultsOf),
                TextSpan(
                  text: '"$query"',
                  style: const TextStyle(
                    color: AppColors.primary500Main,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            children: [
              TextSpan(
                text: '$count ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: hasResults
                      ? AppColors.primary500Main
                      : AppColors.neutral1200,
                ),
              ),
              TextSpan(
                text: context.translate.searchResultsFound,
                style: const TextStyle(color: AppColors.primary500Main),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
