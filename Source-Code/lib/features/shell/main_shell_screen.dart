import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../design_studio/design_studio_tab.dart';
import '../explore/explore_tab.dart';
import '../home/home_tab.dart';
import '../profile/profile_tab.dart';
import '../saved/saved_tab.dart';

/// Root 5-tab navigation shell for **ORNIVA**.
///
/// Uses [IndexedStack] so every tab (`Home`, `Explore`, `Design Studio`,
/// `Saved`, `Profile`) preserves its scroll offset, search query, active
/// filters, and selections whenever the user switches tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.initialIndex = 0,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialIndex;

  // Shared offline saved collection kept in sync across Home, Explore & Saved.
  final Set<String> _savedIds = <String>{'maharani-haar'};

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _toggleSaved(String itemId) {
    setState(() {
      if (!_savedIds.add(itemId)) {
        _savedIds.remove(itemId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          HomeTab(
            savedIds: _savedIds,
            onToggleSave: _toggleSaved,
            onOpenExplore: () => _selectTab(1),
            onOpenStudio: () => _selectTab(2),
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          ),
          ExploreTab(
            savedIds: _savedIds,
            onToggleSave: _toggleSaved,
          ),
          const DesignStudioTab(),
          SavedTab(
            savedIds: _savedIds,
            onToggleSave: _toggleSaved,
            onOpenExplore: () => _selectTab(1),
          ),
          ProfileTab(
            preferences: widget.preferences,
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
            savedCount: _savedIds.length,
          ),
        ],
      ),
      bottomNavigationBar: OrnivaBottomNavBar(
        currentIndex: _currentIndex,
        savedCount: _savedIds.length,
        onTap: _selectTab,
      ),
    );
  }
}
