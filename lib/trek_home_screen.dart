import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'first_aid_screen.dart';
import 'user_role.dart';

class TrekHomeScreen extends StatefulWidget {
  const TrekHomeScreen({
    super.key,
    required this.name,
    required this.role,
    required this.onSignOut,
  });
  final String name;
  final UserRole role;
  final VoidCallback onSignOut;

  @override
  State<TrekHomeScreen> createState() => _TrekHomeScreenState();
}

class _TrekHomeScreenState extends State<TrekHomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(
        name: widget.name,
        role: widget.role,
        onOpen: (tab) => setState(() => _tab = tab),
      ),
      const ItineraryScreen(),
      const PaceScreen(),
      const FirstAidScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.terrain, color: AppColors.forest),
            const SizedBox(width: 8),
            Text(
              'Marga',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Itinerary',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'Pace & ETA',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services),
            label: 'First aid',
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.name,
    required this.role,
    required this.onOpen,
  });
  final String name;
  final UserRole role;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final isGuide = role == UserRole.guide;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        Text(
          'NAMASTE, ${name.split(' ').first.toUpperCase()}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.orangeText,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isGuide
              ? 'Your next trail starts here.'
              : 'The mountains are calling.',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          isGuide
              ? 'Your guide workspace is ready. Prepare a clear plan for your next group.'
              : 'Plan each day, then get an arrival estimate that fits your pace.',
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isGuide ? 'GUIDE WORKSPACE' : 'YOUR NEXT ADVENTURE',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isGuide
                    ? 'Build a day-by-day plan for your group.'
                    : 'Make your route easier to follow.',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.tonalIcon(
                onPressed: () => onOpen(1),
                icon: const Icon(Icons.add_road),
                label: const Text('Open itinerary builder'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'TOOLS FOR YOUR TREK',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.bold, letterSpacing: .8),
        ),
        const SizedBox(height: 12),
        _FeatureTile(
          icon: Icons.route,
          title: 'Day-by-day itinerary',
          subtitle: 'Add stops, walking time and overnight stays',
          onTap: () => onOpen(1),
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          icon: Icons.trending_up,
          title: 'Pace & arrival estimate',
          subtitle: 'Terrain-aware walking speed and live ETA',
          onTap: () => onOpen(2),
        ),
        const SizedBox(height: 10),
        _FeatureTile(
          icon: Icons.medical_services_outlined,
          title: 'Offline first-aid guide',
          subtitle: 'AMS, cold injury and sprain quick steps',
          onTap: () => onOpen(3),
        ),
        const SizedBox(height: 20),
        const _MetricStrip(),
      ],
    );
  }
}

class _MetricStrip extends StatelessWidget {
  const _MetricStrip();
  @override
  Widget build(BuildContext context) => Row(
    children: const [
      Expanded(
        child: _Metric(
          icon: Icons.landscape_outlined,
          value: 'Tobler',
          label: 'Hiking model',
        ),
      ),
      SizedBox(width: 10),
      Expanded(
        child: _Metric(
          icon: Icons.offline_pin_outlined,
          value: 'Saved',
          label: 'On this device',
        ),
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.forest),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              label,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ],
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: AppColors.forestSoft,
        child: Icon(icon, color: AppColors.forest),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
    ),
  );
}

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});
  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  final _tripName = TextEditingController(text: 'Annapurna Base Camp');
  final List<_DayPlan> _days = [
    _DayPlan(
      day: 1,
      from: 'Nayapul',
      to: 'Ghandruk',
      hours: '5.5',
      overnight: 'Ghandruk',
    ),
  ];
  bool _loading = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tripName.dispose();
    for (final d in _days) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('marga_itinerary_v1');
    if (raw != null && mounted) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _tripName.text = data['trip'] as String? ?? _tripName.text;
      for (final d in _days) {
        d.dispose();
      }
      _days
        ..clear()
        ..addAll(
          (data['days'] as List<dynamic>).map(
            (item) => _DayPlan.fromJson(item as Map<String, dynamic>),
          ),
        );
      if (_days.isEmpty) _days.add(_DayPlan(day: 1));
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'marga_itinerary_v1',
      jsonEncode({
        'trip': _tripName.text.trim(),
        'days': _days.map((d) => d.toJson()).toList(),
      }),
    );
    if (mounted) {
      setState(() => _saved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Itinerary saved on this device.')),
      );
    }
  }

  void _addDay() => setState(() {
    _days.add(_DayPlan(day: _days.length + 1));
    _saved = false;
  });

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
      children: [
        Text(
          'Trip plan',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Shape your route one day at a time.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _tripName,
          onChanged: (_) => setState(() => _saved = false),
          decoration: const InputDecoration(
            labelText: 'Trek or trip name',
            prefixIcon: Icon(Icons.terrain),
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < _days.length; i++) ...[
          _DayCard(
            plan: _days[i],
            onChanged: () => setState(() => _saved = false),
            onDelete: _days.length == 1
                ? null
                : () => setState(() {
                    _days.removeAt(i).dispose();
                    for (var n = 0; n < _days.length; n++) {
                      _days[n].day = n + 1;
                    }
                    _saved = false;
                  }),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: _addDay,
          icon: const Icon(Icons.add),
          label: const Text('Add another day'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _save,
          icon: Icon(_saved ? Icons.check : Icons.save_outlined),
          label: Text(_saved ? 'Plan saved' : 'Save itinerary'),
        ),
        const SizedBox(height: 22),
        Text(
          'COMPLETE PLAN',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(letterSpacing: 1, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _PlanPreview(title: _tripName.text, days: _days),
      ],
    );
  }
}

class _DayPlan {
  _DayPlan({
    required this.day,
    String from = '',
    String to = '',
    String hours = '',
    String overnight = '',
  }) : from = TextEditingController(text: from),
       to = TextEditingController(text: to),
       hours = TextEditingController(text: hours),
       overnight = TextEditingController(text: overnight);
  int day;
  final TextEditingController from, to, hours, overnight;
  void dispose() {
    from.dispose();
    to.dispose();
    hours.dispose();
    overnight.dispose();
  }

  Map<String, dynamic> toJson() => {
    'day': day,
    'from': from.text,
    'to': to.text,
    'hours': hours.text,
    'overnight': overnight.text,
  };
  factory _DayPlan.fromJson(Map<String, dynamic> j) => _DayPlan(
    day: j['day'] as int? ?? 1,
    from: j['from'] as String? ?? '',
    to: j['to'] as String? ?? '',
    hours: j['hours'] as String? ?? '',
    overnight: j['overnight'] as String? ?? '',
  );
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.plan,
    required this.onChanged,
    required this.onDelete,
  });
  final _DayPlan plan;
  final VoidCallback onChanged;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.outline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'DAY ${plan.day}',
                style: const TextStyle(
                  color: AppColors.forest,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove day',
              ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _smallField(
                plan.from,
                'Start at',
                Icons.trip_origin,
                onChanged,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                Icons.arrow_forward,
                size: 18,
                color: AppColors.muted,
              ),
            ),
            Expanded(
              child: _smallField(
                plan.to,
                'Destination',
                Icons.place_outlined,
                onChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _smallField(
                plan.hours,
                'Walking hours',
                Icons.schedule,
                onChanged,
                keyboard: TextInputType.number,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _smallField(
                plan.overnight,
                'Overnight stop',
                Icons.hotel_outlined,
                onChanged,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _smallField(
  TextEditingController controller,
  String label,
  IconData icon,
  VoidCallback changed, {
  TextInputType? keyboard,
}) => TextField(
  controller: controller,
  onChanged: (_) => changed(),
  keyboardType: keyboard,
  decoration: InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 18),
    isDense: true,
  ),
);

class _PlanPreview extends StatelessWidget {
  const _PlanPreview({required this.title, required this.days});
  final String title;
  final List<_DayPlan> days;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.forestSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.isEmpty ? 'Untitled trek' : title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 8),
        for (final d in days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.forest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${d.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${d.from.text.isEmpty ? 'Start' : d.from.text} → ${d.to.text.isEmpty ? 'Destination' : d.to.text}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${d.hours.text.isEmpty ? '—' : d.hours.text} walking hours · overnight ${d.overnight.text.isEmpty ? 'not set' : d.overnight.text}',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class PaceScreen extends StatefulWidget {
  const PaceScreen({super.key});
  @override
  State<PaceScreen> createState() => _PaceScreenState();
}

class _PaceScreenState extends State<PaceScreen> {
  final _distance = TextEditingController(text: '12');
  final _elevation = TextEditingController(text: '600');
  final _personalPace = TextEditingController(text: '4.0');
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 0);
  double get distance => double.tryParse(_distance.text) ?? 0;
  double get rise => double.tryParse(_elevation.text) ?? 0;
  double get personal => double.tryParse(_personalPace.text) ?? 0;

  double get speed {
    if (distance <= 0 || personal <= 0) return 0;
    final slope = rise / (distance * 1000);
    final tobler = 6 * math.exp(-3.5 * (slope + 0.05).abs());
    final correction = (personal / 4.5).clamp(.5, 1.5);
    return tobler * correction;
  }

  double get hours => speed <= 0 ? 0 : distance / speed;
  DateTime get arrival {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      _start.hour,
      _start.minute,
    ).add(Duration(minutes: (hours * 60).round()));
  }

  String get duration {
    final mins = (hours * 60).round();
    return '${mins ~/ 60}h ${mins % 60}m';
  }

  @override
  void dispose() {
    _distance.dispose();
    _elevation.dispose();
    _personalPace.dispose();
    super.dispose();
  }

  void _recalc() => setState(() {});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
    children: [
      Text(
        'Pace & arrival',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      const Text(
        'Terrain-aware walking time, adjusted to your pace.',
        style: TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 20),
      _input(
        _distance,
        'Distance',
        'km',
        Icons.straighten,
        _recalc,
        decimals: true,
      ),
      const SizedBox(height: 12),
      _input(
        _elevation,
        'Total elevation gain',
        'm',
        Icons.trending_up,
        _recalc,
      ),
      const SizedBox(height: 12),
      _input(
        _personalPace,
        'Your past pace',
        'km/h',
        Icons.directions_walk,
        _recalc,
        decimals: true,
      ),
      const SizedBox(height: 6),
      const Text(
        'Enter your average speed from previous hikes. The correction is capped at ±50%.',
        style: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: () async {
          final value = await showTimePicker(
            context: context,
            initialTime: _start,
          );
          if (value != null) setState(() => _start = value);
        },
        icon: const Icon(Icons.access_time),
        label: Text('Start time · ${_start.format(context)}'),
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.forest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ESTIMATED ARRIVAL',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              speed <= 0
                  ? 'Add distance and pace'
                  : TimeOfDay.fromDateTime(arrival).format(context),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (speed > 0)
              Text(
                '${arrival.day}/${arrival.month} · $duration of walking',
                style: const TextStyle(color: Colors.white70),
              ),
            const Divider(height: 28, color: Colors.white38),
            Row(
              children: [
                Expanded(
                  child: _result(
                    'Adjusted speed',
                    speed <= 0 ? '—' : '${speed.toStringAsFixed(1)} km/h',
                  ),
                ),
                Expanded(
                  child: _result('Walking time', speed <= 0 ? '—' : duration),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppColors.forest),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Uses Tobler’s hiking function with average uphill grade (elevation gain ÷ distance), then adjusts speed using your past pace. This is a planning estimate; terrain, breaks and weather can change actual arrival time.',
                style: TextStyle(
                  color: AppColors.muted,
                  height: 1.4,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _input(
  TextEditingController controller,
  String label,
  String unit,
  IconData icon,
  VoidCallback changed, {
  bool decimals = false,
}) => TextField(
  controller: controller,
  onChanged: (_) => changed(),
  keyboardType: TextInputType.numberWithOptions(decimal: decimals),
  decoration: InputDecoration(
    labelText: label,
    suffixText: unit,
    prefixIcon: Icon(icon),
  ),
);
Widget _result(String title, String value) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    const SizedBox(height: 3),
    Text(
      value,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 17,
      ),
    ),
  ],
);
