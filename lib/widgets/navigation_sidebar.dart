import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../screens/settings/settings_screen.dart';

class NavigationSidebar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final bool isDirector;
  final List<SidebarItem> items;

  const NavigationSidebar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
    this.isDirector = false,
  });

  @override
  State<NavigationSidebar> createState() => _NavigationSidebarState();
}

class _NavigationSidebarState extends State<NavigationSidebar> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isCollapsed ? 72 : 240,
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          right: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Header / Logo
          _buildHeader(),
          
          const Divider(height: 1, indent: 16, endIndent: 16),
          const SizedBox(height: 12),

          // Menu Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final isSelected = widget.selectedIndex == index;
                return _buildMenuItem(item, index, isSelected);
              },
            ),
          ),

          // Bottom Section
          const Divider(height: 1, indent: 16, endIndent: 16),
          _buildBottomSection(themeProvider),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: _isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
        children: [
          if (!_isCollapsed)
            Flexible(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.movie_filter, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Flexible(
                    child: Text(
                      "Face2Screen",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          IconButton(
            icon: Icon(_isCollapsed ? Icons.menu : Icons.menu_open_rounded),
            onPressed: () => setState(() => _isCollapsed = !_isCollapsed),
            tooltip: _isCollapsed ? "Expand Sidebar" : "Collapse Sidebar",
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(SidebarItem item, int index, bool isSelected) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    
    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: EdgeInsets.symmetric(
        vertical: 12, 
        horizontal: _isCollapsed ? 0 : 16
      ),
      decoration: BoxDecoration(
        color: isSelected ? primaryColor.withValues(alpha: 0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: _isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Icon(
            isSelected ? item.selectedIcon : item.icon,
            color: isSelected ? primaryColor : theme.textTheme.bodyMedium?.color,
            size: 24,
          ),
          if (!_isCollapsed) ...[
            const SizedBox(width: 16),
            Text(
              item.label,
              style: TextStyle(
                color: isSelected ? primaryColor : theme.textTheme.bodyMedium?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
    );

    if (_isCollapsed) {
      content = Tooltip(
        message: item.label,
        preferBelow: false,
        margin: const EdgeInsets.only(left: 10),
        child: content,
      );
    }

    return InkWell(
      onTap: () => widget.onDestinationSelected(index),
      borderRadius: BorderRadius.circular(12),
      child: content,
    );
  }

  Widget _buildBottomSection(ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          _buildBottomAction(
            icon: themeProvider.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            label: themeProvider.isDarkMode ? "Light Mode" : "Dark Mode",
            onTap: () => themeProvider.toggleTheme(!themeProvider.isDarkMode),
          ),
          _buildBottomAction(
            icon: Icons.settings_outlined,
            label: "Settings",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(height: 4),
          _buildBottomAction(
            icon: Icons.logout_rounded,
            label: "Logout",
            color: Colors.redAccent,
            onTap: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final theme = Theme.of(context);
    
    Widget content = Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: EdgeInsets.symmetric(
        vertical: 10, 
        horizontal: _isCollapsed ? 0 : 16
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: _isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? theme.textTheme.bodyMedium?.color, size: 22),
          if (!_isCollapsed) ...[
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: color ?? theme.textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );

    if (_isCollapsed) {
      content = Tooltip(
        message: label,
        preferBelow: false,
        margin: const EdgeInsets.only(left: 10),
        child: content,
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: content,
    );
  }
}

class SidebarItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  SidebarItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
