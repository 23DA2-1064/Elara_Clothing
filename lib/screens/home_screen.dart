import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/app_colors.dart';
import 'shop_home_screen.dart';
import 'wishlist_screen.dart';
import 'categories_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final List<Widget> _screens = [
    const ShopHomeScreen(),
    const WishlistScreen(),
    const CategoriesScreen(isTab: true),
    const CartScreen(isTab: true),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white10
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: theme.cardColor,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: isDark ? Colors.white38 : AppColors.primaryLight,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: [
            BottomNavigationBarItem(
              icon: _buildIcon(Icons.home_outlined, 0),
              activeIcon: _buildIcon(Icons.home, 0),
              label: 'home'.tr(),
            ),
            BottomNavigationBarItem(
              icon: _buildIcon(Icons.favorite_outline, 1),
              activeIcon: _buildIcon(Icons.favorite, 1),
              label: 'Wishlist',
            ),
            BottomNavigationBarItem(
              icon: _buildIcon(Icons.article_outlined, 2),
              activeIcon: _buildIcon(Icons.article, 2),
              label: 'Categories',
            ),
            BottomNavigationBarItem(
              icon: _buildIcon(Icons.shopping_bag_outlined, 3),
              activeIcon: _buildIcon(Icons.shopping_bag, 3),
              label: 'cart'.tr(),
            ),
            BottomNavigationBarItem(
              icon: _buildIcon(Icons.person_outline, 4),
              activeIcon: _buildIcon(Icons.person, 4),
              label: 'profile'.tr(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(IconData icon, int index) {
    bool isSelected = _selectedIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 28),
        if (isSelected) ...[
          const SizedBox(height: 4),
          Container(
            width: 12,
            height: 2,
            decoration: BoxDecoration(
              color: isDark ? Colors.white : AppColors.textPrimary,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ],
    );
  }
}
