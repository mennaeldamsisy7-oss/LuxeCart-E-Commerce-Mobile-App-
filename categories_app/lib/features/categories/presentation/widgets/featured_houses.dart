import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/category_index.dart';

/// One editorial card in the Featured Houses rail.
///
/// These are *design content only*: Meridian Horology and Atelier Milano are
/// fictional houses taken from the LuxeCart design reference. They are not
/// API brands, they have no products of their own, and tapping one simply
/// opens a real category (watches, bags) so the card still goes somewhere
/// honest.
@immutable
class FeaturedHouse {
  const FeaturedHouse({
    required this.name,
    required this.tagline,
    required this.imageCategorySlug,
    required this.targetCategorySlug,
    required this.targetCategoryName,
  });

  final String name;
  final String tagline;

  /// Category whose cover thumbnail is used as the card image.
  final String imageCategorySlug;

  /// Category opened when the card is tapped.
  final String targetCategorySlug;
  final String targetCategoryName;
}

/// The two houses from the design reference.
const List<FeaturedHouse> kFeaturedHouses = <FeaturedHouse>[
  FeaturedHouse(
    name: 'Meridian Horology',
    tagline: 'Timepieces, quietly made',
    imageCategorySlug: 'mens-watches',
    targetCategorySlug: 'mens-watches',
    targetCategoryName: 'Mens Watches',
  ),
  FeaturedHouse(
    name: 'Atelier Milano',
    tagline: 'Leather, cut by hand',
    imageCategorySlug: 'womens-bags',
    targetCategorySlug: 'womens-bags',
    targetCategoryName: 'Womens Bags',
  ),
];

/// Horizontally scrolling rail of [kFeaturedHouses].
class FeaturedHouses extends StatelessWidget {
  const FeaturedHouses({
    super.key,
    required this.index,
    required this.onHouseTap,
  });

  final CategoryIndex index;
  final ValueChanged<FeaturedHouse> onHouseTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        itemCount: kFeaturedHouses.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final house = kFeaturedHouses[i];
          return _HouseCard(
            house: house,
            imageUrl: index.coverFor(house.imageCategorySlug),
            onTap: () => onHouseTap(house),
          );
        },
      ),
    );
  }
}

class _HouseCard extends StatelessWidget {
  const _HouseCard({
    required this.house,
    required this.imageUrl,
    required this.onTap,
  });

  final FeaturedHouse house;
  final String? imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final url = imageUrl;

    return SizedBox(
      width: 232,
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url != null && url.isNotEmpty)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(color: AppColors.primary),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x1410203A),
                      Color(0xE610203A),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'CURATED EDIT',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.goldContainer,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      house.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      house.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.goldSoft,
                      ),
                    ),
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
