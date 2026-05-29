import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/announcement.dart';
import 'models/issue_report.dart';
import 'constants/app_colors.dart';
import 'constants/app_strings.dart';
import 'screens/announcements/announcements_list_screen.dart';
import 'screens/reports/reports_list_screen.dart';
import 'screens/archive/archive_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(AnnouncementAdapter()); // typeId: 0
  Hive.registerAdapter(IssueReportAdapter()); // typeId: 1

  await Hive.openBox<Announcement>(AppStrings.announcementsBox);
  await Hive.openBox<IssueReport>(AppStrings.reportsBox);

  // Step 5: Start the Flutter app.
  runApp(const BarangayBulletinApp());
}

// Root App Widget
class BarangayBulletinApp extends StatelessWidget {
  const BarangayBulletinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barangay Bulletin',
      debugShowCheckedModeBanner: false, // removes the red "debug" banner

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        useMaterial3: true, // use Material 3 design system
        scaffoldBackgroundColor: AppColors.background,
        // Set default font to be slightly rounded and modern
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: false),
        // Style all ElevatedButtons globally
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  // Tracks which tab (0, 1, or 2) is currently selected
  int _currentIndex = 0;

  // The tab labels shown below each BottomNavigationBar icon
  static const List<String> _tabTitles = [
    AppStrings.tabAnnouncements,
    AppStrings.tabReports,
    AppStrings.tabArchive,
  ];

  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(), // Tab 0 navigator
    GlobalKey<NavigatorState>(), // Tab 1 navigator
    GlobalKey<NavigatorState>(), // Tab 2 navigator
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WillPopScope(
        onWillPop: () async {
          // Check if the current tab's navigator can go back
          final canPop =
              _navigatorKeys[_currentIndex].currentState?.canPop() ?? false;
          if (canPop) {
            // Pop within the tab's navigator instead of leaving the app
            _navigatorKeys[_currentIndex].currentState?.pop();
            return false;
          }
          return true;
        },
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildTabNavigator(0, const AnnouncementsListScreen()),
            _buildTabNavigator(1, const ReportsListScreen()),
            _buildTabNavigator(2, const ArchiveScreen()),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        // onTap is called with the index of the tapped tab item
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed, // prevents shifting animation
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.campaign_outlined),
            activeIcon: Icon(Icons.campaign), // filled icon when active
            label: AppStrings.tabAnnouncements,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem_outlined),
            activeIcon: Icon(Icons.report_problem),
            label: AppStrings.tabReports,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.archive_outlined),
            activeIcon: Icon(Icons.archive),
            label: AppStrings.tabArchive,
          ),
        ],
      ),
    );
  }

  Widget _buildTabNavigator(int tabIndex, Widget rootScreen) {
    return Navigator(
      key: _navigatorKeys[tabIndex],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (_) => rootScreen,
          settings: settings,
        );
      },
    );
  }
}
