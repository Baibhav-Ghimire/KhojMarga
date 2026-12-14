import '../models/trek_model.dart';
import '../models/user_profile.dart';

class MockNepalData {
  MockNepalData._();

  static const UserProfile initialUserProfile = UserProfile(
    uid: 'user_margakhoj_01',
    fullName: 'Aarav Gurung',
    email: 'aarav.gurung@margakhoj.np',
    bio: '',
    countryCode: '+977',
    phoneNumber: '9841234210',
    nationality: 'Nepal',
    nationalityFlag: '🇳🇵',
    photoUrl: null,
    hasCustomAvatar: false,
    isPhoneVerified: true,
  );

  static const List<CountryOption> dialCodes = [
    CountryOption(code: 'NP', name: 'Nepal', dialCode: '+977', flag: '🇳🇵'),
    CountryOption(code: 'US', name: 'United States', dialCode: '+1', flag: '🇺🇸'),
    CountryOption(code: 'DE', name: 'Germany', dialCode: '+49', flag: '🇩🇪'),
    CountryOption(code: 'SG', name: 'Singapore', dialCode: '+65', flag: '🇸🇬'),
    CountryOption(code: 'GB', name: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
    CountryOption(code: 'AU', name: 'Australia', dialCode: '+61', flag: '🇦🇺'),
    CountryOption(code: 'IN', name: 'India', dialCode: '+91', flag: '🇮🇳'),
    CountryOption(code: 'FR', name: 'France', dialCode: '+33', flag: '🇫🇷'),
  ];

  static const List<CountryOption> suggestedNationalities = [
    CountryOption(code: 'NP', name: 'Nepal', dialCode: '+977', flag: '🇳🇵'),
    CountryOption(code: 'US', name: 'United States', dialCode: '+1', flag: '🇺🇸'),
    CountryOption(code: 'GB', name: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
    CountryOption(code: 'DE', name: 'Germany', dialCode: '+49', flag: '🇩🇪'),
    CountryOption(code: 'SG', name: 'Singapore', dialCode: '+65', flag: '🇸🇬'),
  ];

  static const List<CountryOption> allNationalities = [
    CountryOption(code: 'AU', name: 'Australia', dialCode: '+61', flag: '🇦🇺'),
    CountryOption(code: 'AT', name: 'Austria', dialCode: '+43', flag: '🇦🇹'),
    CountryOption(code: 'CA', name: 'Canada', dialCode: '+1', flag: '🇨🇦'),
    CountryOption(code: 'CN', name: 'China', dialCode: '+86', flag: '🇨🇳'),
    CountryOption(code: 'FR', name: 'France', dialCode: '+33', flag: '🇫🇷'),
    CountryOption(code: 'DE', name: 'Germany', dialCode: '+49', flag: '🇩🇪'),
    CountryOption(code: 'IN', name: 'India', dialCode: '+91', flag: '🇮🇳'),
    CountryOption(code: 'IT', name: 'Italy', dialCode: '+39', flag: '🇮🇹'),
    CountryOption(code: 'JP', name: 'Japan', dialCode: '+81', flag: '🇯🇵'),
    CountryOption(code: 'NP', name: 'Nepal', dialCode: '+977', flag: '🇳🇵'),
    CountryOption(code: 'NL', name: 'Netherlands', dialCode: '+31', flag: '🇳🇱'),
    CountryOption(code: 'NZ', name: 'New Zealand', dialCode: '+64', flag: '🇳🇿'),
    CountryOption(code: 'SG', name: 'Singapore', dialCode: '+65', flag: '🇸🇬'),
    CountryOption(code: 'KR', name: 'South Korea', dialCode: '+82', flag: '🇰🇷'),
    CountryOption(code: 'ES', name: 'Spain', dialCode: '+34', flag: '🇪🇸'),
    CountryOption(code: 'CH', name: 'Switzerland', dialCode: '+41', flag: '🇨🇭'),
    CountryOption(code: 'GB', name: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
    CountryOption(code: 'US', name: 'United States', dialCode: '+1', flag: '🇺🇸'),
  ];

  static const List<MonthSeasonInfo> _standardHimalayanMonths = [
    MonthSeasonInfo(
      month: 'Jan',
      status: SeasonStatus.offSeason,
      tempRange: '-14°C to 4°C',
      note: 'Crisp blue skies, heavy snow on high passes.',
    ),
    MonthSeasonInfo(
      month: 'Feb',
      status: SeasonStatus.good,
      tempRange: '-10°C to 6°C',
      note: 'Quiet trails; cold nights above 3,500m.',
    ),
    MonthSeasonInfo(
      month: 'Mar',
      status: SeasonStatus.peak,
      tempRange: '-5°C to 12°C',
      note: 'Rhododendrons bloom; stable mountain visibility.',
    ),
    MonthSeasonInfo(
      month: 'Apr',
      status: SeasonStatus.peak,
      tempRange: '-2°C to 15°C',
      note: 'Prime trekking month with mild daytime temperatures.',
    ),
    MonthSeasonInfo(
      month: 'May',
      status: SeasonStatus.good,
      tempRange: '2°C to 18°C',
      note: 'Warm valleys, afternoon clouds build late in month.',
    ),
    MonthSeasonInfo(
      month: 'Jun',
      status: SeasonStatus.offSeason,
      tempRange: '6°C to 20°C',
      note: 'Early monsoon rain and cloudy summit views.',
    ),
    MonthSeasonInfo(
      month: 'Jul',
      status: SeasonStatus.offSeason,
      tempRange: '8°C to 21°C',
      note: 'Peak monsoon; slippery lower trails and leeches.',
    ),
    MonthSeasonInfo(
      month: 'Aug',
      status: SeasonStatus.offSeason,
      tempRange: '7°C to 20°C',
      note: 'Late monsoon; lush green hills, limited visibility.',
    ),
    MonthSeasonInfo(
      month: 'Sep',
      status: SeasonStatus.good,
      tempRange: '4°C to 17°C',
      note: 'Post-monsoon clarity emerges mid-September.',
    ),
    MonthSeasonInfo(
      month: 'Oct',
      status: SeasonStatus.peak,
      tempRange: '-2°C to 14°C',
      note: 'Crystal-clear Himalayan panoramas and festive season.',
    ),
    MonthSeasonInfo(
      month: 'Nov',
      status: SeasonStatus.peak,
      tempRange: '-6°C to 10°C',
      note: 'Dry air, vibrant views, chilly nights at altitude.',
    ),
    MonthSeasonInfo(
      month: 'Dec',
      status: SeasonStatus.good,
      tempRange: '-12°C to 6°C',
      note: 'Clear mornings, fewer crowds, winter gear needed.',
    ),
  ];

  static List<Trek> get allTreks => treks;

  static const List<Trek> treks = [
    Trek(
      id: 'everest-base-camp',
      title: 'Everest Base Camp',
      region: 'Everest',
      difficulty: TrekDifficulty.challenging,
      durationDays: 14,
      maxAltitudeMeters: 5364,
      bestSeasons: ['Spring', 'Autumn'],
      imageUrl:
      'https://images.unsplash.com/photo-1544735716-392fe2489ffa?auto=format&fit=crop&w=1200&q=80',
      distanceKm: '130 km round-trip',
      startPoint: 'Lukla (2,860m)',
      endPoint: 'Lukla (2,860m)',
      accommodationStyle: 'Traditional Sherpa Teahouses',
      overview:
      'Follow the historic Khumbu Valley route through suspension bridges, Sherpa villages, and ancient monasteries to stand beneath the Khumbu Icefall at Everest Base Camp and watch sunrise over Sagarmatha from Kala Patthar.',
      highlights: [
        'Thrilling mountain flight into Tenzing-Hillary Airport (Lukla)',
        'Acclimatization hikes in Namche Bazaar & Dingboche',
        'Spiritual visit to Tengboche Monastery with Ama Dablam backdrop',
        '360° panoramic sunrise from Kala Patthar (5,545m)',
      ],
      altitudeSafetySummary:
      'Above 3,500m, oxygen saturation drops significantly. This itinerary includes two dedicated acclimatization days at Namche Bazaar (3,440m) and Dingboche (4,410m) to keep daily sleeping elevation gain under 500m.',
      amsTips: [
        'Climb high, sleep low — take short afternoon ridge walks on rest days.',
        'Drink 3.5–4 liters of water/electrolytes daily; avoid alcohol.',
        'Monitor Lake Louise symptoms: headache, nausea, dizziness, or insomnia.',
        'Never ascend further with worsening Acute Mountain Sickness symptoms.',
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Fly Kathmandu to Lukla & Trek to Phakding',
          maxElevationMeters: 2860,
          walkingHours: '3–4 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Scenic 35-minute mountain flight to Lukla followed by a gentle descent along the Dudh Koshi River to Phakding.',
        ),
        ItineraryDay(
          day: 2,
          title: 'Phakding to Namche Bazaar',
          maxElevationMeters: 3440,
          walkingHours: '5–6 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Cross the iconic Hillary Suspension Bridge and climb through pine forests into the vibrant Sherpa capital of Namche.',
        ),
        ItineraryDay(
          day: 3,
          title: 'Acclimatization Day in Namche Bazaar',
          maxElevationMeters: 3880,
          walkingHours: '3–4 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Morning hike up to Hotel Everest View for first views of Everest, Lhotse, and Ama Dablam, then descend to sleep at 3,440m.',
        ),
        ItineraryDay(
          day: 8,
          title: 'Lobuche to Gorak Shep & Everest Base Camp',
          maxElevationMeters: 5364,
          walkingHours: '7–8 hrs',
          accommodation: 'High-Altitude Teahouse',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Traverse the lateral moraine of the Khumbu Glacier to Gorak Shep and continue to Everest Base Camp.',
        ),
        ItineraryDay(
          day: 9,
          title: 'Kala Patthar Sunrise & Descend to Pheriche',
          maxElevationMeters: 5545,
          walkingHours: '6–7 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Pre-dawn ascent of Kala Patthar for golden light on Mount Everest before descending rapidly to oxygen-rich Pheriche.',
        ),
      ],
      permits: [
        TrekPermit(
          name: 'Khumbu Pasang Lhamu Rural Municipality Entry Permit',
          authority: 'Local Municipality (Collected in Lukla/Monjo)',
          feeNpr: 'NPR 2,000',
          feeUsd: '~\$15 USD',
          notes: 'Mandatory local entry fee replacing TIMS in the Khumbu region.',
        ),
        TrekPermit(
          name: 'Sagarmatha National Park Entry Permit',
          authority: 'Department of National Parks & Wildlife Conservation',
          feeNpr: 'NPR 3,000 (Foreign) / NPR 1,500 (SAARC)',
          feeUsd: '~\$23 USD',
          notes: 'Issued in Kathmandu (NTB) or at the Monjo park entrance gate.',
        ),
      ],
      monthlyGuide: _standardHimalayanMonths,
    ),
    Trek(
      id: 'annapurna-circuit',
      title: 'Annapurna Circuit',
      region: 'Annapurna',
      difficulty: TrekDifficulty.moderate,
      durationDays: 12,
      maxAltitudeMeters: 5416,
      bestSeasons: ['Spring', 'Autumn'],
      imageUrl:
      'https://images.unsplash.com/photo-1585409677983-0f6c41ca9c3b?auto=format&fit=crop&w=1200&q=80',
      distanceKm: '160 km',
      startPoint: 'Chame / Dharapani (2,670m)',
      endPoint: 'Jomsom / Pokhara (2,720m)',
      accommodationStyle: 'Mountain Teahouses & Apple-Orchard Lodges',
      overview:
      'One of the world’s great high-altitude traverses, circling the Annapurna massif from lush Marsyangdi gorges through Tibetan-influenced Manang across Thorong La Pass (5,416m) into the arid Kali Gandaki Valley.',
      highlights: [
        'Cross Thorong La Pass (5,416m) — one of the highest trekking passes',
        'Cultural immersion in Manang and sacred Muktinath Temple',
        'Dramatic climate shift from alpine pine forests to Mustang desert',
        'Natural hot springs at Tatopani and lakeside relaxation in Pokhara',
      ],
      altitudeSafetySummary:
      'The crossing of Thorong La Pass (5,416m) requires a pre-dawn start from Thorong Phedi or High Camp. Spend a full acclimatization day in Manang (3,540m) and attend the Himalayan Rescue Association altitude talk.',
      amsTips: [
        'Attend the afternoon HRA altitude briefing in Manang.',
        'Start the Thorong La push by 4:30 AM before afternoon valley winds pick up.',
        'Keep warm layers and windproof gloves accessible in your daypack.',
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Drive Kathmandu to Dharapani via Besisahar',
          maxElevationMeters: 1960,
          walkingHours: '6–7 hrs drive',
          accommodation: 'Teahouse Lodge',
          meals: 'Lunch, Dinner',
          description:
          'Follow the Trishuli and Marsyangdi rivers into the foothills of the Annapurna Himalaya.',
        ),
        ItineraryDay(
          day: 4,
          title: 'Upper Pisang to Manang',
          maxElevationMeters: 3540,
          walkingHours: '5–6 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'High-route trail past Ghyaru and Ngawal with sweeping views of Annapurna II, III, IV, and Gangapurna.',
        ),
        ItineraryDay(
          day: 5,
          title: 'Acclimatization Day in Manang',
          maxElevationMeters: 3800,
          walkingHours: '3 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Hike to Gangapurna Lake or Chongkor Viewpoint and inspect gear for the pass crossing.',
        ),
        ItineraryDay(
          day: 8,
          title: 'Cross Thorong La Pass (5,416m) to Muktinath',
          maxElevationMeters: 5416,
          walkingHours: '8–9 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Steep climb to prayer-flag-draped Thorong La Pass followed by a long descent to Muktinath (3,800m).',
        ),
      ],
      permits: [
        TrekPermit(
          name: 'Annapurna Conservation Area Permit (ACAP)',
          authority: 'National Trust for Nature Conservation (NTNC)',
          feeNpr: 'NPR 3,000 (Foreign) / NPR 1,000 (SAARC)',
          feeUsd: '~\$23 USD',
          notes: 'Checked at Dharapani, Manang, and Jomsom checkpoints.',
        ),
        TrekPermit(
          name: 'TIMS Card (Trekkers’ Information Management System)',
          authority: 'Nepal Tourism Board / TAAN',
          feeNpr: 'NPR 2,000',
          feeUsd: '~\$15 USD',
          notes: 'Issued through registered trekking agencies in Kathmandu or Pokhara.',
        ),
      ],
      monthlyGuide: _standardHimalayanMonths,
    ),
    Trek(
      id: 'manaslu-circuit',
      title: 'Manaslu Circuit',
      region: 'Manaslu',
      difficulty: TrekDifficulty.challenging,
      durationDays: 15,
      maxAltitudeMeters: 5106,
      bestSeasons: ['Spring', 'Autumn'],
      imageUrl:
      'https://images.unsplash.com/photo-1605640840605-14ac1855827b?auto=format&fit=crop&w=1200&q=80',
      distanceKm: '177 km',
      startPoint: 'Machha Khola (930m)',
      endPoint: 'Dharapani (1,960m)',
      accommodationStyle: 'Remote Community Teahouses',
      overview:
      'A wild, crowd-free circuit around Mount Manaslu (8,163m), the eighth-highest peak on Earth. Ascend the dramatic Budhi Gandaki gorge into Tibetan borderlands before crossing the glaciated Larkya La Pass (5,106m).',
      highlights: [
        'Close-up views of Mount Manaslu (8,163m) from Samagaon & Birendra Lake',
        'Authentic Nubri Tibetan monasteries, mani walls, and chortens',
        'Crossing the dramatic, glacier-flanked Larkya La Pass (5,106m)',
        'Restricted-area trail with far fewer crowds than Everest or Annapurna',
      ],
      altitudeSafetySummary:
      'Manaslu is a remote restricted region with limited road evacuation options. Acclimatization in Samagaon (3,530m) and Samdo (3,875m) is critical prior to attempting Larkya La Pass.',
      amsTips: [
        'Licensed Nepali guide is legally mandatory for the Manaslu Restricted Area.',
        'Carry microspikes during early spring or late autumn for icy sections on Larkya La.',
        'Take an active rest day in Samagaon with a hike toward Manaslu Base Camp.',
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Drive Kathmandu to Machha Khola',
          maxElevationMeters: 930,
          walkingHours: '7–8 hrs drive',
          accommodation: 'Teahouse Lodge',
          meals: 'Lunch, Dinner',
          description:
          'Overland journey through Arughat and Soti Khola into the Budhi Gandaki valley.',
        ),
        ItineraryDay(
          day: 7,
          title: 'Namrung to Samagaon',
          maxElevationMeters: 3530,
          walkingHours: '6–7 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Enter the wide alpine valley beneath Manaslu’s towering north face and Pungyen Glacier.',
        ),
        ItineraryDay(
          day: 11,
          title: 'Cross Larkya La Pass (5,106m) to Bimthang',
          maxElevationMeters: 5106,
          walkingHours: '8–9 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Traverse glacial moraines over Larkya La with views of Himlung, Cheo, and Annapurna II.',
        ),
      ],
      permits: [
        TrekPermit(
          name: 'Manaslu Restricted Area Permit (RAP)',
          authority: 'Department of Immigration, Nepal',
          feeNpr: 'NPR 13,500+ (Seasonal)',
          feeUsd: '\$100 USD (Sep–Nov) / \$75 USD (Dec–Aug)',
          notes: 'Requires minimum 2 trekkers and a licensed Nepali guide.',
        ),
        TrekPermit(
          name: 'Manaslu Conservation Area Permit (MCAP)',
          authority: 'NTNC',
          feeNpr: 'NPR 3,000',
          feeUsd: '~\$23 USD',
          notes: 'Required from Jagat onward.',
        ),
        TrekPermit(
          name: 'Annapurna Conservation Area Permit (ACAP)',
          authority: 'NTNC',
          feeNpr: 'NPR 3,000',
          feeUsd: '~\$23 USD',
          notes: 'Required where the trail exits into Dharapani.',
        ),
      ],
      monthlyGuide: _standardHimalayanMonths,
    ),
    Trek(
      id: 'mardi-himal',
      title: 'Mardi Himal',
      region: 'Annapurna',
      difficulty: TrekDifficulty.moderate,
      durationDays: 6,
      maxAltitudeMeters: 4500,
      bestSeasons: ['Spring', 'Autumn'],
      imageUrl:
      'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=1200&q=80',
      distanceKm: '48 km',
      startPoint: 'Kande (1,770m)',
      endPoint: 'Siding / Pokhara (1,700m)',
      accommodationStyle: 'Cozy Ridge Teahouses',
      overview:
      'A hidden-gem ridge trek just north of Pokhara climbing from mossy rhododendron cloud forests to a knife-edge alpine ridge right beneath Machhapuchhre (Fishtail) and Annapurna South.',
      highlights: [
        'Jaw-dropping close-up views of Machhapuchhre (6,993m)',
        'Dramatic high-ridge walk from High Camp (3,580m) to Viewpoint (4,500m)',
        'Quick 45-minute drive from Pokhara to trailhead',
        'Ideal short high-altitude trek under one week',
      ],
      altitudeSafetySummary:
      'Mardi Himal gains elevation quickly from Pokhara (820m) to High Camp (3,580m) in just 3 days. Pace your ascent slowly from Forest Camp to High Camp.',
      amsTips: [
        'Walk at a conversational pace between Low Camp and High Camp.',
        'Start the Base Camp ridge push early for clear views and warmer footing.',
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Drive Pokhara to Kande & Trek to Deurali',
          maxElevationMeters: 2100,
          walkingHours: '4–5 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Lunch, Dinner',
          description:
          'Ascend past Australian Camp through lush forest ridges with views of Dhaulagiri and Annapurna South.',
        ),
        ItineraryDay(
          day: 3,
          title: 'Low Camp to High Camp',
          maxElevationMeters: 3580,
          walkingHours: '4 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Emerge above the treeline onto an open grassy ridge staring directly at Fishtail.',
        ),
        ItineraryDay(
          day: 4,
          title: 'Mardi Himal Base Camp (4,500m) & Descend to Low Camp',
          maxElevationMeters: 4500,
          walkingHours: '6–7 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Sunrise ridge hike to Mardi Himal Base Camp before descending back below treeline.',
        ),
      ],
      permits: [
        TrekPermit(
          name: 'Annapurna Conservation Area Permit (ACAP)',
          authority: 'NTNC',
          feeNpr: 'NPR 3,000 (Foreign) / NPR 1,000 (SAARC)',
          feeUsd: '~\$23 USD',
          notes: 'Available at Nepal Tourism Board offices in Pokhara or Kathmandu.',
        ),
        TrekPermit(
          name: 'TIMS Card',
          authority: 'Nepal Tourism Board / TAAN',
          feeNpr: 'NPR 2,000',
          feeUsd: '~\$15 USD',
          notes: 'Mandatory trekker registration card.',
        ),
      ],
      monthlyGuide: _standardHimalayanMonths,
    ),
    Trek(
      id: 'ghorepani-poon-hill',
      title: 'Ghorepani Poon Hill',
      region: 'Annapurna',
      difficulty: TrekDifficulty.easy,
      durationDays: 5,
      maxAltitudeMeters: 3210,
      bestSeasons: ['Spring', 'Autumn', 'Winter'],
      imageUrl:
      'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80',
      distanceKm: '42 km',
      startPoint: 'Nayapul / Ulleri (1,070m)',
      endPoint: 'Ghandruk / Nayapul (1,940m)',
      accommodationStyle: 'Comfortable Gurung & Magar Teahouses',
      overview:
      'Nepal’s most beloved beginner-friendly panorama trek. Wind through stone-stepped Magar and Gurung villages and vibrant spring rhododendron forests for an unforgettable sunrise over Dhaulagiri and Annapurna.',
      highlights: [
        'Golden sunrise over 8,000m giants Dhaulagiri & Annapurna I from Poon Hill',
        'Cultural stay in traditional stone-roofed Ghandruk village',
        'Low altitude risk (max 3,210m) — great for families & first-timers',
        'Accessible year-round including crisp winter months',
      ],
      altitudeSafetySummary:
      'Maximum elevation is 3,210m at Poon Hill, making severe altitude sickness rare. However, the famous 3,200+ stone steps at Ulleri require steady pacing and trekking poles to protect knees.',
      amsTips: [
        'Use trekking poles on the Ulleri and Ghandruk stone staircases.',
        'Bring a warm fleece and headlamp for the 45-minute pre-dawn climb to Poon Hill.',
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Drive Pokhara to Tikhedhunga & Climb to Ulleri',
          maxElevationMeters: 2070,
          walkingHours: '4 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Lunch, Dinner',
          description:
          'Ascend the iconic stone staircase to Ulleri village overlooking terraced hillsides.',
        ),
        ItineraryDay(
          day: 2,
          title: 'Ulleri to Ghorepani',
          maxElevationMeters: 2874,
          walkingHours: '4–5 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Walk beneath oak and rhododendron canopies into the bustling ridge settlement of Ghorepani.',
        ),
        ItineraryDay(
          day: 3,
          title: 'Poon Hill Sunrise (3,210m) & Trek to Tadapani',
          maxElevationMeters: 3210,
          walkingHours: '6 hrs',
          accommodation: 'Teahouse Lodge',
          meals: 'Breakfast, Lunch, Dinner',
          description:
          'Dawn hike to Poon Hill viewpoint followed by a scenic forest ridge walk to Tadapani.',
        ),
      ],
      permits: [
        TrekPermit(
          name: 'Annapurna Conservation Area Permit (ACAP)',
          authority: 'NTNC',
          feeNpr: 'NPR 3,000 (Foreign) / NPR 1,000 (SAARC)',
          feeUsd: '~\$23 USD',
          notes: 'Checked at Birethanti and Ghorepani checkpoints.',
        ),
        TrekPermit(
          name: 'TIMS Card',
          authority: 'Nepal Tourism Board / TAAN',
          feeNpr: 'NPR 2,000',
          feeUsd: '~\$15 USD',
          notes: 'Required for all Annapurna trail sectors.',
        ),
      ],
      monthlyGuide: _standardHimalayanMonths,
    ),
  ];
}