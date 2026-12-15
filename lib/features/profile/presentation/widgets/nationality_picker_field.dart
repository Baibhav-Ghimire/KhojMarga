import 'package:flutter/material.dart';

class CountryItem {
  final String code; // ISO 3166-1 alpha-2 (e.g. NP)
  final String name; // Display name (e.g. Nepal)
  final String flag; // Emoji flag (e.g. 🇳🇵)

  const CountryItem({
    required this.code,
    required this.name,
    required this.flag,
  });
}

const List<CountryItem> kPopularCountries = [
  CountryItem(code: 'NP', name: 'Nepal', flag: '🇳🇵'),
  CountryItem(code: 'IN', name: 'India', flag: '🇮🇳'),
  CountryItem(code: 'US', name: 'United States', flag: '🇺🇸'),
  CountryItem(code: 'GB', name: 'United Kingdom', flag: '🇬🇧'),
  CountryItem(code: 'CA', name: 'Canada', flag: '🇨🇦'),
  CountryItem(code: 'AU', name: 'Australia', flag: '🇦🇺'),
  CountryItem(code: 'DE', name: 'Germany', flag: '🇩🇪'),
  CountryItem(code: 'FR', name: 'France', flag: '🇫🇷'),
  CountryItem(code: 'ES', name: 'Spain', flag: '🇪🇸'),
  CountryItem(code: 'IT', name: 'Italy', flag: '🇮🇹'),
  CountryItem(code: 'JP', name: 'Japan', flag: '🇯🇵'),
  CountryItem(code: 'CN', name: 'China', flag: '🇨🇳'),
  CountryItem(code: 'KR', name: 'South Korea', flag: '🇰🇷'),
  CountryItem(code: 'SG', name: 'Singapore', flag: '🇸🇬'),
  CountryItem(code: 'MY', name: 'Malaysia', flag: '🇲🇾'),
  CountryItem(code: 'TH', name: 'Thailand', flag: '🇹🇭'),
  CountryItem(code: 'NL', name: 'Netherlands', flag: '🇳🇱'),
  CountryItem(code: 'CH', name: 'Switzerland', flag: '🇨🇭'),
  CountryItem(code: 'NZ', name: 'New Zealand', flag: '🇳🇿'),
  CountryItem(code: 'ZA', name: 'South Africa', flag: '🇿🇦'),
  CountryItem(code: 'BR', name: 'Brazil', flag: '🇧🇷'),
  CountryItem(code: 'AR', name: 'Argentina', flag: '🇦🇷'),
  CountryItem(code: 'MX', name: 'Mexico', flag: '🇲🇽'),
  CountryItem(code: 'IL', name: 'Israel', flag: '🇮🇱'),
  CountryItem(code: 'AT', name: 'Austria', flag: '🇦🇹'),
  CountryItem(code: 'SE', name: 'Sweden', flag: '🇸🇪'),
  CountryItem(code: 'NO', name: 'Norway', flag: '🇳🇴'),
  CountryItem(code: 'DK', name: 'Denmark', flag: '🇩🇰'),
  CountryItem(code: 'FI', name: 'Finland', flag: '🇫🇮'),
  CountryItem(code: 'IE', name: 'Ireland', flag: '🇮🇪'),
];

class NationalityPickerField extends StatelessWidget {
  final String? selectedCode;
  final String? selectedName;
  final ValueChanged<CountryItem?> onChanged;

  const NationalityPickerField({
    super.key,
    this.selectedCode,
    this.selectedName,
    required this.onChanged,
  });

  CountryItem? get _selectedCountry {
    if (selectedCode != null && selectedCode!.isNotEmpty) {
      return kPopularCountries.firstWhere(
        (c) => c.code.toLowerCase() == selectedCode!.toLowerCase(),
        orElse: () => CountryItem(
          code: selectedCode!,
          name: selectedName ?? selectedCode!,
          flag: '🌐',
        ),
      );
    }
    return null;
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet<CountryItem>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _CountrySearchSheet(initialSelected: selectedCode),
    ).then((selected) {
      if (selected != null) {
        onChanged(selected);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = _selectedCountry;

    return InkWell(
      onTap: () => _showPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Nationality',
          hintText: 'Select country',
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.arrow_drop_down),
        ),
        child: country != null
            ? Row(
                children: [
                  Text(country.flag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(country.name),
                ],
              )
            : const Text(
                'Select country',
                style: TextStyle(color: Colors.grey),
              ),
      ),
    );
  }
}

class _CountrySearchSheet extends StatefulWidget {
  final String? initialSelected;

  const _CountrySearchSheet({this.initialSelected});

  @override
  State<_CountrySearchSheet> createState() => _CountrySearchSheetState();
}

class _CountrySearchSheetState extends State<_CountrySearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CountryItem> get _filtered {
    if (_query.trim().isEmpty) return kPopularCountries;
    final q = _query.trim().toLowerCase();
    return kPopularCountries
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _filtered;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            'Select Nationality',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search country...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final country = items[index];
                final isSelected = widget.initialSelected != null &&
                    widget.initialSelected!.toLowerCase() ==
                        country.code.toLowerCase();

                return ListTile(
                  leading: Text(country.flag, style: const TextStyle(fontSize: 24)),
                  title: Text(country.name),
                  trailing: isSelected
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : null,
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
