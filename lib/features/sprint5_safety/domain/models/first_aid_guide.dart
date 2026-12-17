class FirstAidGuide {
  const FirstAidGuide({
    required this.id,
    required this.title,
    required this.symptoms,
    required this.immediateSteps,
    required this.redFlags,
    required this.medicalDisclaimer,
  });

  final String id;
  final String title;
  final List<String> symptoms;
  final List<String> immediateSteps;
  final List<String> redFlags;
  final String medicalDisclaimer;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'symptoms': symptoms,
        'immediateSteps': immediateSteps,
        'redFlags': redFlags,
        'medicalDisclaimer': medicalDisclaimer,
      };

  factory FirstAidGuide.fromMap(Map<dynamic, dynamic> map) =>
      FirstAidGuide(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        symptoms: List<String>.from(map['symptoms'] as List? ?? const []),
        immediateSteps:
            List<String>.from(map['immediateSteps'] as List? ?? const []),
        redFlags: List<String>.from(map['redFlags'] as List? ?? const []),
        medicalDisclaimer: map['medicalDisclaimer']?.toString() ??
            'Seek professional or emergency medical care for severe or worsening symptoms.',
      );
}
