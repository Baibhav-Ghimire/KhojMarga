import 'package:flutter/material.dart';

import '../data/mock_nepal.dart';
import '../models/trek_model.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/trek_card.dart';
import '../widgets/trek_states.dart';

class DiscoverScreen extends StatefulWidget {
  final UserProfile userProfile;
  final Set<String> savedTrekIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<Trek> onOpenTrekDetail;
  final VoidCallback onAvatarTap;

  const DiscoverScreen({
    super.key,
    required this.userProfile,
    required this.savedTrekIds,
    required this.onToggleSave,
    required this.onOpenTrekDetail,
    required this.onAvatarTap,
  });

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _selectedRegions = {};
  Set<TrekDifficulty> _selectedDifficulties = {};
  Set<DurationRange> _selectedDurations = {};
  Set<String> _selectedSeasons = {};

  static const List<String> _regions = [
    'Everest',
    'Annapurna',
    'Langtang',
    'Manaslu',
  ];
  static const List<String> _seasons = ['Spring', 'Autumn', 'Winter'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      _selectedRegions.length +
          _selectedDifficulties.length +
          _selectedDurations.length +
          _selectedSeasons.length;

  bool get _hasAnyFilterOrQuery =>
      _searchQuery.trim().isNotEmpty || _activeFilterCount > 0;

  List<Trek> get _filteredTreks {
    // TODO: Connect Firebase Firestore collection('treks') query & real-time stream
    return MockNepalData.treks.where((trek) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isNotEmpty) {
        final matchTitle = trek.title.toLowerCase().contains(q);
        final matchRegion = trek.region.toLowerCase().contains(q);
        final matchOverview = trek.overview.toLowerCase().contains(q);
        if (!matchTitle && !matchRegion && !matchOverview) return false;
      }

      if (_selectedRegions.isNotEmpty &&
          !_selectedRegions.contains(trek.region)) {
        return false;
      }

      if (_selectedDifficulties.isNotEmpty &&
          !_selectedDifficulties.contains(trek.difficulty)) {
        return false;
      }

      if (_selectedDurations.isNotEmpty &&
          !_selectedDurations.any((range) => range.matches(trek.durationDays))) {
        return false;
      }

      if (_selectedSeasons.isNotEmpty &&
          !trek.bestSeasons.any((s) => _selectedSeasons.contains(s))) {
        return false;
      }

      return true;
    }).toList();
  }

  void _clearAll() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedRegions.clear();
      _selectedDifficulties.clear();
      _selectedDurations.clear();
      _selectedSeasons.clear();
    });
  }

  Future<void> _openFilterSheet() async {
    final tempRegions = Set<String>.from(_selectedRegions);
    final tempDifficulties = Set<TrekDifficulty>.from(_selectedDifficulties);
    final tempDurations = Set<DurationRange>.from(_selectedDurations);
    final tempSeasons = Set<String>.from(_selectedSeasons);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textTheme = Theme.of(context).textTheme;

            int previewCount() {
              return MockNepalData.treks.where((trek) {
                if (tempRegions.isNotEmpty &&
                    !tempRegions.contains(trek.region)) {
                  return false;
                }
                if (tempDifficulties.isNotEmpty &&
                    !tempDifficulties.contains(trek.difficulty)) {
                  return false;
                }
                if (tempDurations.isNotEmpty &&
                    !tempDurations.any((r) => r.matches(trek.durationDays))) {
                  return false;
                }
                if (tempSeasons.isNotEmpty &&
                    !trek.bestSeasons.any((s) => tempSeasons.contains(s))) {
                  return false;
                }
                return true;
              }).length;
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.92,
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Text('Filter Treks', style: textTheme.titleLarge),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Close filters',
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.outlineVariant),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          Text('Region', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: _regions.map((region) {
                              final selected = tempRegions.contains(region);
                              return FilterChip(
                                label: Text(region),
                                selected: selected,
                                onSelected: (val) {
                                  setSheetState(() {
                                    val
                                        ? tempRegions.add(region)
                                        : tempRegions.remove(region);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Difficulty', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: TrekDifficulty.values.map((diff) {
                              final selected = tempDifficulties.contains(diff);
                              return FilterChip(
                                label: Text(diff.label),
                                selected: selected,
                                onSelected: (val) {
                                  setSheetState(() {
                                    val
                                        ? tempDifficulties.add(diff)
                                        : tempDifficulties.remove(diff);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Duration', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: DurationRange.values.map((range) {
                              final selected = tempDurations.contains(range);
                              return FilterChip(
                                label: Text(range.label),
                                selected: selected,
                                onSelected: (val) {
                                  setSheetState(() {
                                    val
                                        ? tempDurations.add(range)
                                        : tempDurations.remove(range);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Best Season', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: _seasons.map((season) {
                              final selected = tempSeasons.contains(season);
                              return FilterChip(
                                label: Text(season),
                                selected: selected,
                                onSelected: (val) {
                                  setSheetState(() {
                                    val
                                        ? tempSeasons.add(season)
                                        : tempSeasons.remove(season);
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    // Sticky Bottom Actions
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(color: AppColors.outlineVariant),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setSheetState(() {
                                  tempRegions.clear();
                                  tempDifficulties.clear();
                                  tempDurations.clear();
                                  tempSeasons.clear();
                                });
                              },
                              child: const Text('Reset'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: () {
                                setState(() {
                                  _selectedRegions = tempRegions;
                                  _selectedDifficulties = tempDifficulties;
                                  _selectedDurations = tempDurations;
                                  _selectedSeasons = tempSeasons;
                                });
                                Navigator.pop(ctx);
                              },
                              child: Text('Show Results (${previewCount()})'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _filteredTreks;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 1. Top Brand App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.terrain_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 20,
                                height: 1.1,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Marga',
                                  style: TextStyle(color: AppColors.primary),
                                ),
                                TextSpan(
                                  text: 'खोज',
                                  style: TextStyle(color: AppColors.brandAccent),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'TRAVEL SMART, TREK FAR',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label: 'Open Profile',
                      button: true,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onAvatarTap,
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primaryContainer,
                            child: Text(
                              widget.userProfile.initials,
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Hero Greeting & Search + Filter Row
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXPLORE NEPAL',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.brandAccent,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Find a trail that moves you.',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'Search treks, regions, peaks...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Semantics(
                          label: 'Open trek filters',
                          button: true,
                          child: Badge(
                            isLabelVisible: _activeFilterCount > 0,
                            label: Text('$_activeFilterCount'),
                            backgroundColor: AppColors.brandAccent,
                            child: Material(
                              color: AppColors.primary,
                              borderRadius:
                              BorderRadius.circular(AppRadius.input),
                              child: InkWell(
                                borderRadius:
                                BorderRadius.circular(AppRadius.input),
                                onTap: _openFilterSheet,
                                child: const SizedBox(
                                  width: 52,
                                  height: 52,
                                  child: Icon(
                                    Icons.tune_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3. Quick-Filter Horizontal Chip Strip
            SliverToBoxAdapter(
              child: SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  children: [
                    ..._regions.map((region) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(region),
                        selected: _selectedRegions.contains(region),
                        onSelected: (val) {
                          setState(() {
                            val
                                ? _selectedRegions.add(region)
                                : _selectedRegions.remove(region);
                          });
                        },
                      ),
                    )),
                    ...TrekDifficulty.values.map((diff) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(diff.label),
                        selected: _selectedDifficulties.contains(diff),
                        onSelected: (val) {
                          setState(() {
                            val
                                ? _selectedDifficulties.add(diff)
                                : _selectedDifficulties.remove(diff);
                          });
                        },
                      ),
                    )),
                    ...DurationRange.values.map((dur) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(dur.label),
                        selected: _selectedDurations.contains(dur),
                        onSelected: (val) {
                          setState(() {
                            val
                                ? _selectedDurations.add(dur)
                                : _selectedDurations.remove(dur);
                          });
                        },
                      ),
                    )),
                    ..._seasons.map((season) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(season),
                        selected: _selectedSeasons.contains(season),
                        onSelected: (val) {
                          setState(() {
                            val
                                ? _selectedSeasons.add(season)
                                : _selectedSeasons.remove(season);
                          });
                        },
                      ),
                    )),
                  ],
                ),
              ),
            ),

            // 4. Results Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Text('Recommended treks', style: textTheme.titleMedium),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        '${results.length} ${results.length == 1 ? 'route' : 'routes'}',
                        style: AppTheme.monoStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (_hasAnyFilterOrQuery)
                      TextButton(
                        onPressed: _clearAll,
                        child: const Text('Clear all'),
                      ),
                  ],
                ),
              ),
            ),

            // 5. Trek Cards List or Empty State
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: TrekEmptyState(
                  title: 'No treks match your filters',
                  subtitle:
                  'Try adjusting your region, duration, or season selections to explore more Himalayan trails.',
                  actionLabel: 'Clear all filters',
                  onAction: _clearAll,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.lg),
                  itemBuilder: (context, index) {
                    final trek = results[index];
                    return TrekCard(
                      trek: trek,
                      isSaved: widget.savedTrekIds.contains(trek.id),
                      onTap: () => widget.onOpenTrekDetail(trek),
                      onToggleSave: () => widget.onToggleSave(trek.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}