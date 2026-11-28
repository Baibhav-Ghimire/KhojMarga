import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'models/trek_model.dart';
import 'screens/profile_screen.dart';
import 'screens/trek_search_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KhojMargaApp()));
}

class KhojMargaApp extends StatelessWidget {
  const KhojMargaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const _MainNavigationShell(),
    );
  }
}

class _MainNavigationShell extends StatefulWidget {
  const _MainNavigationShell();

  @override
  State<_MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<_MainNavigationShell> {
  // Starts on index 0 -> TrekSearchScreen
  int _selectedIndex = 0;

  static const List<TrekModel> _sampleTreks = [
    TrekModel(
      id: 'mardi-himal',
      name: 'Mardi Himal Trek',
      region: 'Annapurna',
      difficulty: 'Moderate',
      durationDays: 5,
      bestSeason: 'Autumn & Spring',
      maxAltitude: 4500,
      requiredPermits: [
        PermitInfo(
          code: 'ACAP',
          name: 'Annapurna Conservation Area Permit',
          fee: 'NPR 3,000',
        ),
        PermitInfo(
          code: 'TIMS',
          name: 'Trekkers Information Management System',
          fee: 'NPR 2,000',
        ),
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Kande to Forest Camp',
          description: 'Climb through dense rhododendron and oak forest.',
          altitudeMeters: 2520,
          distanceKm: '7.5 km',
        ),
        ItineraryDay(
          day: 2,
          title: 'Forest Camp to High Camp',
          description: 'Ascend above the tree line with ridge views.',
          altitudeMeters: 3580,
          distanceKm: '6.0 km',
        ),
        ItineraryDay(
          day: 3,
          title: 'High Camp to Mardi Himal Viewpoint & Siding',
          description: 'Early morning ridge push facing Machhapuchhre, then descend.',
          altitudeMeters: 4500,
          distanceKm: '11.0 km',
        ),
      ],
    ),
    TrekModel(
      id: 'langtang-valley',
      name: 'Langtang Valley Trek',
      region: 'Langtang',
      difficulty: 'Moderate',
      durationDays: 7,
      bestSeason: 'Spring & Autumn',
      maxAltitude: 4984,
      requiredPermits: [
        PermitInfo(
          code: 'LNP',
          name: 'Langtang National Park Entry Permit',
          fee: 'NPR 3,000',
        ),
        PermitInfo(
          code: 'TIMS',
          name: 'Trekkers Information Management System',
          fee: 'NPR 2,000',
        ),
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Syabrubesi to Lama Hotel',
          description: 'Follow the Bhote Koshi and Langtang Khola trails.',
          altitudeMeters: 2470,
          distanceKm: '11.2 km',
        ),
        ItineraryDay(
          day: 2,
          title: 'Kyanjin Gompa to Tsergo Ri',
          description: 'Acclimatization hike overlooking the Langtang range.',
          altitudeMeters: 4984,
          distanceKm: '8.4 km',
        ),
      ],
    ),
    TrekModel(
      id: 'ebc-trek',
      name: 'Everest Base Camp Trek',
      region: 'Everest',
      difficulty: 'Strenuous',
      durationDays: 12,
      bestSeason: 'Autumn',
      maxAltitude: 5364,
      requiredPermits: [
        PermitInfo(
          code: 'SNP',
          name: 'Sagarmatha National Park Entry Permit',
          fee: 'NPR 3,000',
        ),
        PermitInfo(
          code: 'RM',
          name: 'Khumbu Pasang Lhamu Rural Municipality Permit',
          fee: 'NPR 2,000',
        ),
      ],
      itinerary: [
        ItineraryDay(
          day: 1,
          title: 'Lukla to Phakding',
          description: 'Gentle descent along the Dudh Koshi river valley.',
          altitudeMeters: 2610,
          distanceKm: '8.0 km',
        ),
        ItineraryDay(
          day: 2,
          title: 'Namche Bazaar to Everest Base Camp',
          description: 'Reach base camp at the foot of Khumbu Icefall.',
          altitudeMeters: 5364,
          distanceKm: '14.5 km',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      const TrekSearchScreen(treks: _sampleTreks),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Treks',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}