import 'package:flutter/material.dart';
import 'actor_home_screen.dart';
import 'matches_screen.dart';
import 'actor_profile_screen.dart';
import 'add_project_screen.dart';
import '../common/chats_screen.dart';
import '../common/search_users_screen.dart';
import '../settings/settings_screen.dart';
import '../common/notifications_screen.dart';
import '../../widgets/navigation_sidebar.dart';

class ActorDashboard extends StatefulWidget {
  const ActorDashboard({super.key});

  @override
  State<ActorDashboard> createState() => _ActorDashboardState();
}

class _ActorDashboardState extends State<ActorDashboard> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _pages = [
    const ActorHomeScreen(),
    const SearchUsersScreen(),
    const MatchesScreen(),
    const ChatsScreen(),
    const ActorProfileScreen(),
  ];

  final List<String> _titles = ["Home", "Search", "Matches", "Chats", "Profile"];

  final List<SidebarItem> _sidebarItems = [
    SidebarItem(label: "Home", icon: Icons.home_outlined, selectedIcon: Icons.home),
    SidebarItem(label: "Search", icon: Icons.search_outlined, selectedIcon: Icons.search),
    SidebarItem(label: "Post Experience", icon: Icons.add_circle_outline, selectedIcon: Icons.add_circle),
    SidebarItem(label: "Matches", icon: Icons.auto_awesome_outlined, selectedIcon: Icons.auto_awesome),
    SidebarItem(label: "Chats", icon: Icons.chat_bubble_outline, selectedIcon: Icons.chat_bubble),
    SidebarItem(label: "Profile", icon: Icons.person_outline, selectedIcon: Icons.person),
  ];

  void _onItemTapped(int sidebarIndex) {
    if (sidebarIndex == 2) { // Post Experience
      Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProjectScreen()));
    } else {
      setState(() {
        if (sidebarIndex == 0) {
          _currentIndex = 0; // Home
        } else if (sidebarIndex == 1) {
          _currentIndex = 1; // Search
        } else if (sidebarIndex == 3) {
          _currentIndex = 2; // Matches
        } else if (sidebarIndex == 4) {
          _currentIndex = 3; // Chats
        } else if (sidebarIndex == 5) {
          _currentIndex = 4; // Profile
        }
      });
    }
  }

  int _getSidebarIndex() {
    switch (_currentIndex) {
      case 0:
        return 0; // Home
      case 1:
        return 1; // Search
      case 2:
        return 3; // Matches
      case 3:
        return 4; // Chats
      case 4:
        return 5; // Profile
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      key: _scaffoldKey,
      appBar: isDesktop
          ? null
          : AppBar(
              title: Text(_titles[_currentIndex]),
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => NotificationsScreen()),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
      drawer: isDesktop
          ? null
          : Drawer(
        child: NavigationSidebar(
          selectedIndex: _getSidebarIndex(),
          onDestinationSelected: (idx) {
            _onItemTapped(idx);
            Navigator.pop(context);
          },
          items: _sidebarItems,
        ),
      ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationSidebar(
              selectedIndex: _getSidebarIndex(),
              onDestinationSelected: _onItemTapped,
              items: _sidebarItems,
            ),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
    );
  }
}
