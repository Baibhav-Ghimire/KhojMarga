import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/models/first_aid_guide.dart';

class FirstAidRepository {
  static const medicalDisclaimer =
      'Seek professional or emergency medical care for severe or worsening symptoms.';

  static const bundledGuides = <FirstAidGuide>[
    FirstAidGuide(
      id: 'ams',
      title: 'Altitude Sickness (AMS)',
      symptoms: ['Headache', 'Nausea', 'Dizziness', 'Unusual fatigue'],
      immediateSteps: [
        'Stop ascending and rest at the current altitude.',
        'Keep the person with a companion and avoid exertion.',
        'Descend and seek medical help if symptoms persist or worsen.',
        'Arrange immediate assisted descent for confusion or breathlessness at rest.',
      ],
      redFlags: [
        'Confusion',
        'Poor coordination',
        'Breathlessness at rest',
        'Worsening symptoms',
      ],
      medicalDisclaimer: medicalDisclaimer,
    ),
    FirstAidGuide(
      id: 'hypothermia',
      title: 'Hypothermia',
      symptoms: ['Shivering', 'Cold skin', 'Slurred speech', 'Confusion'],
      immediateSteps: [
        'Move to shelter and protect from wind and cold ground.',
        'Remove wet clothing gently and add dry insulating layers.',
        'Stay with the person and monitor breathing.',
        'Arrange evacuation or emergency rescue.',
      ],
      redFlags: ['Low responsiveness', 'Slow breathing', 'Loss of consciousness'],
      medicalDisclaimer: medicalDisclaimer,
    ),
    FirstAidGuide(
      id: 'frostbite',
      title: 'Frostbite',
      symptoms: ['Numbness', 'Pale or waxy skin', 'Hard skin', 'Blisters'],
      immediateSteps: [
        'Get out of the cold and protect the affected area.',
        'Remove tight items before swelling begins.',
        'Prevent refreezing; warm gently only if refreezing is unlikely.',
        'Loosely cover and seek medical evaluation.',
      ],
      redFlags: ['Dark or hard tissue', 'Large blisters', 'Numbness that persists'],
      medicalDisclaimer: medicalDisclaimer,
    ),
    FirstAidGuide(
      id: 'sprains',
      title: 'Sprains',
      symptoms: ['Pain', 'Swelling', 'Reduced movement', 'Tenderness'],
      immediateSteps: [
        'Stop activity and protect the injured area.',
        'Rest and avoid painful weight-bearing.',
        'Apply a wrapped cold pack for up to 20 minutes.',
        'Use a supportive bandage and elevate the injury.',
      ],
      redFlags: ['Deformity', 'Numbness', 'Blue or grey skin', 'Unable to bear weight'],
      medicalDisclaimer: medicalDisclaimer,
    ),
  ];

  Future<Box<dynamic>> _getBox() async {
    if (!Hive.isBoxOpen(AppConstants.firstAidGuidesBoxName)) {
      return Hive.openBox(AppConstants.firstAidGuidesBoxName);
    }
    return Hive.box(AppConstants.firstAidGuidesBoxName);
  }

  Future<List<FirstAidGuide>> getGuides() async {
    final box = await _getBox();
    final cached = box.values
        .whereType<Map>()
        .map(FirstAidGuide.fromMap)
        .toList();
    if (cached.isNotEmpty) return cached;
    await box.clear();
    for (final guide in bundledGuides) {
      await box.put(guide.id, guide.toMap());
    }
    return bundledGuides;
  }
}
