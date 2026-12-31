import 'package:client/core/constants/breakpoints.dart';
import 'package:client/features/account/presentation/account.dart';
import 'package:client/features/home/presentation/home.dart';
import 'package:client/features/complaints/presentation/my_issues.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class HostellerTabs extends StatefulWidget {
  const HostellerTabs({super.key});

  @override
  State<HostellerTabs> createState() => _HostellerTabsState();
}

class _HostellerTabsState extends State<HostellerTabs> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const Home(),
      const MyIssues(),
      const AccountScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= Breakpoints.compact;

        if (isWide) {
          return Scaffold(
            backgroundColor: AppColors.surfaceCanvas,
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: AppColors.surfaceContainerLow,
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _currentIndex = index),
                  extended: constraints.maxWidth >= Breakpoints.medium + 140,
                  indicatorColor: AppColors.primaryAccent.withValues(
                    alpha: 0.2,
                  ),
                  selectedIconTheme: const IconThemeData(
                    color: AppColors.primary,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: AppColors.outline,
                  ),
                  selectedLabelTextStyle: GoogleFonts.plusJakartaSans(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  unselectedLabelTextStyle: GoogleFonts.plusJakartaSans(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: Text('Dashboard'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.list_outlined),
                      selectedIcon: Icon(Icons.list),
                      label: Text('My Issues'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Account'),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 0.8,
                  color: AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
                Expanded(child: pages[_currentIndex]),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLowest,
          body: pages[_currentIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            backgroundColor: AppColors.surfaceContainerLow,
            indicatorColor: AppColors.primaryAccent.withValues(alpha: 0.2),
            surfaceTintColor: Colors.transparent,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.outline,
              );
            }),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined, color: AppColors.outline),
                selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_outlined, color: AppColors.outline),
                selectedIcon: Icon(Icons.list, color: AppColors.primary),
                label: 'My Issues',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, color: AppColors.outline),
                selectedIcon: Icon(Icons.person, color: AppColors.primary),
                label: 'Account',
              ),
            ],
          ),
        );
      },
    );
  }
}
