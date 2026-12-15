import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// Brief, bundled first-aid references for use without a network connection.
/// This is not a diagnosis or a substitute for trained medical care.
class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  final _search = TextEditingController();
  String _query = '';

  static const _guides = <_GuideData>[
    _GuideData(
      title: 'Altitude sickness (AMS)',
      subtitle: 'Headache, nausea, dizziness or unusual fatigue after ascent',
      icon: Icons.terrain,
      danger: 'Confusion, poor coordination, breathlessness at rest, or a worsening condition is an emergency.',
      steps: [
        'Stop ascending. Do not sleep at a higher altitude while symptoms are present.',
        'Rest at the same altitude and keep the person with a companion. Avoid exertion.',
        'If symptoms worsen or do not improve, descend to a lower altitude and seek medical help.',
        'Confusion, poor coordination, or breathlessness at rest can signal severe altitude illness: arrange immediate assisted descent and emergency rescue. Give oxygen only if available and you are trained to use it.',
      ],
      avoid: 'Do not leave the person alone or continue upward. Medication decisions should be made with a clinician.',
      source: 'CDC Yellow Book: High-Altitude Travel and Altitude Illness',
    ),
    _GuideData(
      title: 'Hypothermia',
      subtitle: 'Shivering, cold skin, slurred speech, tiredness or confusion',
      icon: Icons.ac_unit,
      danger: 'Suspected hypothermia is a medical emergency. Contact local rescue or emergency services.',
      steps: [
        'Move to shelter, protect the person from wind and cold ground, and call for medical help.',
        'Remove wet clothing if you can do so gently; wrap them in dry layers or a sleeping bag and cover the head.',
        'Keep them still and stay with them. If fully awake and able to swallow, offer a warm non-alcoholic drink.',
        'Monitor breathing and responsiveness while arranging evacuation.',
      ],
      avoid: 'Do not rub the limbs, use direct intense heat, give alcohol, or give a drink to someone drowsy or unconscious.',
      source: 'NHS: Hypothermia',
    ),
    _GuideData(
      title: 'Frostbite',
      subtitle: 'Numbness, pale or waxy skin, hard frozen skin or blisters',
      icon: Icons.severe_cold,
      danger: 'Get medical help promptly. Frostbite can cause permanent tissue damage.',
      steps: [
        'Get out of the cold and protect the area. Remove rings or tight items before swelling starts.',
        'Do not thaw the area if it could freeze again before reaching care.',
        'If refreezing can be prevented, gently warm the area in warm, not hot, water; then dry and loosely cover it.',
        'Arrange medical evaluation and keep the person warm overall.',
      ],
      avoid: 'Do not rub, massage, walk on frostbitten feet if avoidable, or warm the area against a fire, radiator or hot bottle.',
      source: 'NHS: Frostbite',
    ),
    _GuideData(
      title: 'Sprain or strain',
      subtitle: 'Pain and swelling after twisting or overstretching a joint or muscle',
      icon: Icons.healing_outlined,
      danger: 'Seek urgent care for deformity, numbness or tingling, blue or grey skin, or a cold limb; a fracture may need to be ruled out.',
      steps: [
        'Stop the activity and protect the injured area from further injury.',
        'Rest it and avoid putting weight on it if that causes significant pain.',
        'Apply a cold pack wrapped in cloth for up to 20 minutes at a time. Never put ice directly on skin.',
        'Use a supportive bandage if available and comfortable; loosen it if numbness, tingling, or colour change occurs. Elevate the injury when possible.',
      ],
      avoid: 'For the first couple of days, avoid heat, alcohol and massage. Do not tightly wrap an area that is becoming numb or discoloured.',
      source: 'NHS: Sprains and strains',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _guides.where((guide) {
      final value = '${guide.title} ${guide.subtitle}'.toLowerCase();
      return value.contains(_query.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
      children: [
        Text(
          'Trail first aid',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Quick reference for common mountain conditions.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.warningContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Offline guide · This is basic first-aid information, not a diagnosis or medical treatment. For severe or worsening symptoms, contact local rescue or emergency services.',
                  style: TextStyle(height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value.trim()),
          decoration: InputDecoration(
            hintText: 'Search first-aid topics',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No matching guide. Try AMS, cold, frostbite or sprain.',
            ),
          ),
        for (final guide in visible) ...[
          _GuideCard(guide: guide),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        const Text(
          'Reference sources: CDC Yellow Book and NHS condition guidance. Check current local emergency procedures before your trek.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _GuideData {
  const _GuideData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.danger,
    required this.steps,
    required this.avoid,
    required this.source,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String danger;
  final List<String> steps;
  final String avoid;
  final String source;
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});
  final _GuideData guide;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryContainer,
        child: Icon(guide.icon, color: AppColors.primary),
      ),
      title: Text(
        guide.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(guide.subtitle),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _Callout(text: guide.danger),
        const SizedBox(height: 12),
        for (var i = 0; i < guide.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.primaryContainer,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(guide.steps[i])),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Avoid: ${guide.avoid}',
            style: const TextStyle(
              color: AppColors.warning,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Source: ${guide.source}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Callout extends StatelessWidget {
  const _Callout({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.warningContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppColors.warning,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    ),
  );
}
