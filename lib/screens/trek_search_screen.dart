import 'dart:async';
import 'package:flutter/material.dart';
import '../models/trek_model.dart';
import 'trek_detail_screen.dart';

class TrekSearchScreen extends StatefulWidget {
  final List<Trek> treks;

  const TrekSearchScreen({
    super.key,
    required this.treks,
  });

  @override
  State<TrekSearchScreen> createState() => _TrekSearchScreenState();
}

class _TrekSearchScreenState extends State<TrekSearchScreen> {
  static const List<String> _regions = ['All', 'Annapurna', 'Everest', 'Langtang', 'Manaslu'];
  static const List<String> _difficulties = ['All', 'Easy', 'Moderate', 'Challenging'];
  static const List<String> _durations = [
    'All',
    'Short (<7d)',
    'Medium (7-12d)',
    'Long (13d+)',
  ];
  static const List<String> _seasons = ['All', 'Spring', 'Autumn'];

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  String _query = '';
  String _selectedRegion = 'All';
  String _selectedDifficulty = 'All';
  String _selectedDuration = 'All';
  String _selectedSeason = 'All';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _query = value.trim().toLowerCase());
    });
  }

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedRegion = 'All';
      _selectedDifficulty = 'All';
      _selectedDuration = 'All';
      _selectedSeason = 'All';
    });
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _selectedRegion != 'All' ||
      _selectedDifficulty != 'All' ||
      _selectedDuration != 'All' ||
      _selectedSeason != 'All';

  List<Trek> get _filteredTreks {
    return widget.treks.where((trek) {
      final matchesQuery = _query.isEmpty ||
          trek.title.toLowerCase().contains(_query) ||
          trek.region.toLowerCase().contains(_query);

      final matchesRegion = _selectedRegion == 'All' || trek.region == _selectedRegion;

      final matchesDifficulty = _selectedDifficulty == 'All' ||
          trek.difficulty.label.toLowerCase() == _selectedDifficulty.toLowerCase();

      final matchesSeason = _selectedSeason == 'All' ||
          trek.primarySeasonsLabel.toLowerCase().contains(_selectedSeason.toLowerCase());

      bool matchesDuration = true;
      if (_selectedDuration == 'Short (<7d)') {
        matchesDuration = trek.durationDays < 7;
      } else if (_selectedDuration == 'Medium (7-12d)') {
        matchesDuration = trek.durationDays >= 7 && trek.durationDays <= 12;
      } else if (_selectedDuration == 'Long (13d+)') {
        matchesDuration = trek.durationDays >= 13;
      }

      return matchesQuery &&
          matchesRegion &&
          matchesDifficulty &&
          matchesSeason &&
          matchesDuration;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredTreks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Treks'),
        actions: [
          if (_hasActiveFilters)
            TextButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.clear_all, size: 18),
              label: const Text('Clear Filters'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search trek name or region...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _debounce?.cancel();
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterDropdown(
                  label: 'Region',
                  value: _selectedRegion,
                  items: _regions,
                  onChanged: (v) => setState(() => _selectedRegion = v),
                ),
                const SizedBox(width: 8),
                _FilterDropdown(
                  label: 'Difficulty',
                  value: _selectedDifficulty,
                  items: _difficulties,
                  onChanged: (v) => setState(() => _selectedDifficulty = v),
                ),
                const SizedBox(width: 8),
                _FilterDropdown(
                  label: 'Duration',
                  value: _selectedDuration,
                  items: _durations,
                  onChanged: (v) => setState(() => _selectedDuration = v),
                ),
                const SizedBox(width: 8),
                _FilterDropdown(
                  label: 'Season',
                  value: _selectedSeason,
                  items: _seasons,
                  onChanged: (v) => setState(() => _selectedSeason = v),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.terrain, size: 48),
                        const SizedBox(height: 8),
                        const Text('No matching treks found.'),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _resetFilters,
                          child: const Text('Reset / Clear Filters'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final trek = results[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TrekDetailScreen(trek: trek),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        trek.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Chip(
                                      label: Text(trek.difficulty.label),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${trek.region} • ${trek.durationDays} days • Max ${trek.formattedAltitude}',
                                ),
                                const SizedBox(height: 8),
                                Chip(
                                  label: Text('Best Season: ${trek.primarySeasonsLabel}'),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final active = value != 'All';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: active
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item == 'All' ? '$label: All' : item),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}
