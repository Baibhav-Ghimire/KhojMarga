import 'package:flutter/material.dart';

import '../models/trek_model.dart';
import '../theme/app_theme.dart';

class TrekDetailScreen extends StatefulWidget {
  final Trek trek;
  final bool isSaved;
  final bool isPlanned;
  final VoidCallback? onToggleSave;
  final VoidCallback? onPlanTrek;

  const TrekDetailScreen({
    super.key,
    required this.trek,
    this.isSaved = false,
    this.isPlanned = false,
    this.onToggleSave,
    this.onPlanTrek,
  });

  @override
  State<TrekDetailScreen> createState() => _TrekDetailScreenState();
}

class _TrekDetailScreenState extends State<TrekDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Set<int> _expandedDays = {1};
  late bool _planned;

  /// Saved state is owned by the caller (single source of truth), so the
  /// heart can never drift from the Saved tab / trek cards.
  bool get _saved => widget.isSaved;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _planned = widget.isPlanned;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleSaveTap() {
    final willBeSaved = !_saved;
    widget.onToggleSave?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          willBeSaved
              ? 'Saved ${widget.trek.title} to your wishlist'
              : 'Removed ${widget.trek.title} from saved treks',
        ),
      ),
    );
  }

  void _handlePlanTap() {
    setState(() => _planned = true);
    widget.onPlanTrek?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.trek.title} added to your Trip Plan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trek = widget.trek;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // 1. Collapsible Hero Image Header
            SliverAppBar(
              expandedHeight: 270,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              leading: Padding(
                padding: const EdgeInsets.all(6),
                child: _CircleActionButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: () => Navigator.pop(context),
                ),
              ),
              actions: [
                _CircleActionButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Share trek',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Share link copied for ${trek.title}'),
                      ),
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
                _CircleActionButton(
                  icon: _saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: _saved ? AppColors.brandAccent : AppColors.textPrimary,
                  tooltip: _saved ? 'Unsave trek' : 'Save trek',
                  onTap: _handleSaveTap,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      trek.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.primaryContainer,
                        child: const Icon(
                          Icons.terrain_rounded,
                          size: 64,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.42),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.lg,
                      bottom: AppSpacing.lg,
                      right: AppSpacing.lg,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(AppRadius.chip),
                            ),
                            child: Text(
                              '${trek.region.toUpperCase()} REGION',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            trek.title,
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. 4-Stat Summary Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'DURATION',
                            value: '${trek.durationDays} Days',
                            icon: Icons.schedule_rounded,
                          ),
                        ),
                        _VerticalDivider(),
                        Expanded(
                          child: _StatTile(
                            label: 'MAX ALTITUDE',
                            value: trek.formattedAltitude,
                            icon: Icons.landscape_rounded,
                          ),
                        ),
                        _VerticalDivider(),
                        Expanded(
                          child: _StatTile(
                            label: 'DIFFICULTY',
                            value: trek.difficulty.label,
                            icon: Icons.trending_up_rounded,
                          ),
                        ),
                        _VerticalDivider(),
                        Expanded(
                          child: _StatTile(
                            label: 'BEST SEASON',
                            value: trek.bestSeasons.first,
                            icon: Icons.wb_sunny_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. Pinned Section TabBar
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelStyle: textTheme.labelLarge,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Itinerary'),
                    Tab(text: 'Permits & Altitude'),
                    Tab(text: 'Best Season'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _OverviewTab(trek: trek),
            _ItineraryTab(
              trek: trek,
              expandedDays: _expandedDays,
              onToggleDay: (day) {
                setState(() {
                  _expandedDays.contains(day)
                      ? _expandedDays.remove(day)
                      : _expandedDays.add(day);
                });
              },
            ),
            _PermitsAndAltitudeTab(trek: trek),
            _BestSeasonTab(trek: trek),
          ],
        ),
      ),

      // 4. Sticky Bottom CTA Bar
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _handleSaveTap,
                  icon: Icon(
                    _saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _saved ? AppColors.secondary : AppColors.primary,
                    size: 20,
                  ),
                  label: Text(_saved ? 'Saved' : 'Save Trek'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _handlePlanTap,
                  icon: Icon(
                    _planned
                        ? Icons.check_circle_rounded
                        : Icons.map_outlined,
                    size: 20,
                  ),
                  label: Text(_planned ? 'Added to Plan' : 'Plan This Trek'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    this.iconColor,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tooltip,
      button: true,
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 21,
              color: iconColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTheme.monoStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(fontSize: 9.5),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.outlineVariant,
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 1;
  @override
  double get maxExtent => tabBar.preferredSize.height + 1;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}

class _OverviewTab extends StatelessWidget {
  final Trek trek;
  const _OverviewTab({required this.trek});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('About this trek', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(
          trek.overview,
          style: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Route Highlights', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        ...trek.highlights.map(
              (item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    item,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Key Trail Facts', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                _FactRow(label: 'Total Distance', value: trek.distanceKm),
                const Divider(height: 20, color: AppColors.outlineVariant),
                _FactRow(label: 'Start Point', value: trek.startPoint),
                const Divider(height: 20, color: AppColors.outlineVariant),
                _FactRow(label: 'End Point', value: trek.endPoint),
                const Divider(height: 20, color: AppColors.outlineVariant),
                _FactRow(
                  label: 'Accommodation',
                  value: trek.accommodationStyle,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;
  const _FactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            style: textTheme.titleSmall,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _ItineraryTab extends StatelessWidget {
  final Trek trek;
  final Set<int> expandedDays;
  final ValueChanged<int> onToggleDay;

  const _ItineraryTab({
    required this.trek,
    required this.expandedDays,
    required this.onToggleDay,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: trek.itinerary.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final item = trek.itinerary[index];
        final isExpanded = expandedDays.contains(item.day);
        final dayLabel = 'DAY ${item.day.toString().padLeft(2, '0')}';

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onToggleDay(item.day),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          dayLabel,
                          style: AppTheme.monoStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${item.maxElevationMeters}m',
                        style: AppTheme.monoStyle(
                          fontSize: 12.5,
                          color: AppColors.secondary,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isExpanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(item.title, style: textTheme.titleMedium),
                  if (isExpanded) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(item.description, style: textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _MiniTag(
                          icon: Icons.directions_walk_rounded,
                          text: item.walkingHours,
                        ),
                        _MiniTag(
                          icon: Icons.cabin_outlined,
                          text: item.accommodation,
                        ),
                        _MiniTag(
                          icon: Icons.restaurant_outlined,
                          text: item.meals,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniTag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(text, style: textTheme.bodySmall),
      ],
    );
  }
}

class _PermitsAndAltitudeTab extends StatelessWidget {
  final Trek trek;
  const _PermitsAndAltitudeTab({required this.trek});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Altitude & AMS Safety Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.warningContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.health_and_safety_outlined,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Altitude & AMS Safety (${trek.formattedAltitude})',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                trek.altitudeSafetySummary,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...trek.amsTips.map(
                    (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Text(
                          tip,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Required Trekking Permits', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        ...trek.permits.map(
              (permit) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.badge_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(permit.name, style: textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(permit.authority, style: textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        '${permit.feeNpr}  •  ${permit.feeUsd}',
                        style: AppTheme.monoStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(permit.notes, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BestSeasonTab extends StatelessWidget {
  final Trek trek;
  const _BestSeasonTab({required this.trek});

  Color _statusBg(SeasonStatus s) {
    switch (s) {
      case SeasonStatus.peak:
        return AppColors.successContainer;
      case SeasonStatus.good:
        return AppColors.warningContainer;
      case SeasonStatus.offSeason:
        return AppColors.surfaceVariant;
    }
  }

  Color _statusFg(SeasonStatus s) {
    switch (s) {
      case SeasonStatus.peak:
        return AppColors.success;
      case SeasonStatus.good:
        return AppColors.warning;
      case SeasonStatus.offSeason:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          'Best Windows: ${trek.primarySeasonsLabel}',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Month-by-month trail & weather guidance for ${trek.region} Region.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trek.monthlyGuide.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.32,
          ),
          itemBuilder: (context, index) {
            final item = trek.monthlyGuide[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(item.month, style: textTheme.titleMedium),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _statusBg(item.status),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.status == SeasonStatus.offSeason
                                ? 'Off-Season'
                                : item.status.label,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: _statusFg(item.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.tempRange,
                      style: AppTheme.monoStyle(
                        fontSize: 11.5,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        item.note,
                        style: textTheme.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}