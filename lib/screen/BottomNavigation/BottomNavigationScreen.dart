// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:motion_tab_bar/MotionTabBar.dart';
import 'package:rpskindisease/screen/HomeScreen/HomeScreen.dart';
import 'package:rpskindisease/screen/ProfileScreen/ProfileScreen.dart';
import 'package:rpskindisease/screen/dog_skin_disease/dog_skin_disease_identification.dart';
import 'package:rpskindisease/screen/history/prediction_history_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  final List<String> _tabs = ["Home", "Disease", "History", "Profile"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    if (index < 0 || index >= _tabs.length) return;
    setState(() {
      _selectedIndex = index;
      _tabController.animateTo(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          HomeScreenPage(
            onNavigateToDisease: () => _goToTab(1),
            onNavigateToTab: _goToTab,
          ),
          const DogSkinDiseaseIdentifyScreen(),
          const PredictionHistoryScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: MotionTabBar(
        initialSelectedTab: _tabs[_selectedIndex],
        labels: _tabs,
        icons: const [
          Icons.home_rounded,
          Icons.medical_information_rounded,
          Icons.history_rounded,
          Icons.person_rounded,
        ],
        tabSize: 50,
        tabBarHeight: 64,
        textStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
        tabIconColor: scheme.onSurfaceVariant,
        tabIconSize: 26.0,
        tabIconSelectedSize: 24.0,
        tabSelectedColor: scheme.primary,
        tabIconSelectedColor: scheme.onPrimary,
        tabBarColor: scheme.surfaceContainerHighest,
        onTabItemSelected: (int index) {
          setState(() {
            _selectedIndex = index;
            _tabController.index = index;
          });
        },
      ),
    );
  }
}
