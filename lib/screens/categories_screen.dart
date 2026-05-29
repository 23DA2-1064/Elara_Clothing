import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_colors.dart';
import '../models/product_model.dart';
import 'product_list_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'package:easy_localization/easy_localization.dart';

class CategoriesScreen extends StatefulWidget {
  final String? initialCategory;
  final bool isTab;
  const CategoriesScreen({super.key, this.initialCategory, this.isTab = false});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? expandedCategory;

  @override
  void initState() {
    super.initState();
    expandedCategory = widget.initialCategory ?? 'Men Fashion';

    _cleanupBrokenProduct();
  }

  Future<void> _cleanupBrokenProduct() async {
    final firestore = FirebaseFirestore.instance;
    
    // Delete known broken products
    final brokenNames = ['Classic Modern Jacket', 'Aura Heritage Jean'];
    for (var name in brokenNames) {
      final snapshot = await firestore
          .collection('products')
          .where('name', isEqualTo: name)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }

    // Delete products with empty name or missing essential fields
    final allProducts = await firestore.collection('products').get();
    for (var doc in allProducts.docs) {
      final data = doc.data();
      final name = data['name'] as String?;
      final imageUrl = data['imageUrl'] as String?;
      
      if (name == null || name.trim().isEmpty || imageUrl == null || imageUrl.trim().isEmpty) {
        await doc.reference.delete();
      }
    }
  }

  Future<void> _seedFirestore() async {
    try {
      final firestore = FirebaseFirestore.instance;

      final existingProducts = await firestore.collection('products').get();
      for (var doc in existingProducts.docs) {
        await doc.reference.delete();
      }

      final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
        rootBundle,
      );
      final List<String> imagePaths = manifest
          .listAssets()
          .where(
            (String key) =>
                key.startsWith('assets/images/') &&
                (key.endsWith('.jpg') ||
                    key.endsWith('.png') ||
                    key.endsWith('.webp') ||
                    key.endsWith('.avif')),
          )
          .toList();

      int count = 0;

      for (String path in imagePaths) {
        final parts = path.split('/');
        if (parts.length >= 4) {
          final category = parts[2].replaceAll('_', ' ');
          final subCategory = parts[3].replaceAll('_', ' ');

          final docRef = firestore.collection('products').doc();
          final product = Product(
            id: docRef.id,
            name:
                '${subCategory[0].toUpperCase()}${subCategory.substring(1)} Item ${count + 1}',
            description:
                'Premium quality $subCategory in $category collection.',
            price: 29.99 + (count % 10) * 10,
            imageUrl: path,
            category: category,
            subCategory: subCategory,
          );

          await docRef.set(product.toMap());
          count++;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Seeded $count products!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error seeding: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Row(
                children: [
                  if (Navigator.canPop(context))
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  Expanded(
                    child: Text(
                      'categories'.tr(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.shopping_cart_outlined,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.sync, color: Colors.grey),
                    onPressed: _seedFirestore,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SearchScreen()),
                ),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : const Color(0xFFE8E8E0),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      const Icon(Icons.search, color: Colors.grey),
                      const SizedBox(width: 12),
                      Text(
                        'search'.tr(),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _buildCategoryItem(
                    'Men Fashion',
                    'assets/images/Men_Fashion/jackets/1.webp',
                    ['T-Shirts', 'Shirts', 'Pants', 'Jackets'],
                  ),
                  _buildCategoryItem(
                    'Women Style',
                    'assets/images/Women_Style/jackets/105.jpg',
                    ['Tops', 'Skirts', 'Jeans', 'Jackets', 'Sarees'],
                  ),
                  _buildCategoryItem(
                    'Kids & Baby',
                    'assets/images/Kids&Baby/new_born/129.jpg',
                    ['T-Shirts', 'Pants', 'Shoes', 'New born'],
                  ),
                  _buildCategoryItem(
                    'Accessories',
                    'assets/images/Accessories/bracelets/143.jpg',
                    ['Necklaces', 'Bracelets', 'Rings', 'Earrings'],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.isTab
          ? null
          : Container(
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
                currentIndex: 2,
                onTap: (index) {
                  if (index == 2) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(initialIndex: index),
                    ),
                    (route) => false,
                  );
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: theme.cardColor,
                elevation: 0,
                selectedItemColor: AppColors.primary,
                unselectedItemColor: isDark
                    ? Colors.white38
                    : AppColors.primaryLight,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                items: [
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(context, Icons.home_outlined, false),
                    activeIcon: _buildNavIcon(context, Icons.home, true),
                    label: 'home'.tr(),
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(context, Icons.favorite_outline, false),
                    activeIcon: _buildNavIcon(context, Icons.favorite, true),
                    label: 'Wishlist',
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(context, Icons.article_outlined, true),
                    activeIcon: _buildNavIcon(context, Icons.article, true),
                    label: 'categories'.tr(),
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(
                      context,
                      Icons.shopping_bag_outlined,
                      false,
                    ),
                    activeIcon: _buildNavIcon(
                      context,
                      Icons.shopping_bag,
                      true,
                    ),
                    label: 'cart'.tr(),
                  ),
                  BottomNavigationBarItem(
                    icon: _buildNavIcon(context, Icons.person_outline, false),
                    activeIcon: _buildNavIcon(context, Icons.person, true),
                    label: 'profile'.tr(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildNavIcon(BuildContext context, IconData icon, bool isSelected) {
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

  Widget _buildCategoryItem(
    String title,
    String imageUrl,
    List<String> subcategories,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool isExpanded = expandedCategory == title;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _safeNetworkImage(
                imageUrl,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: isDark ? Colors.white : Colors.black,
            ),
            onTap: () {
              setState(() {
                expandedCategory = isExpanded ? null : title;
              });
            },
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: subcategories
                    .map((sub) => _buildSubCategory(title, sub))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubCategory(String mainCategory, String subCategory) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductListScreen(
              categoryName: mainCategory,
              subCategoryName: subCategory,
            ),
          ),
        );
      },
      child: Container(
        width: (MediaQuery.of(context).size.width - 84) / 2,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.transparent,
          border: Border.all(
            color: isDark ? Colors.white24 : AppColors.primaryLight,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            subCategory,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _safeNetworkImage(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    if (url.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
        ),
      );
    }

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey,
              ),
            ),
          );
        },
      );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: Colors.grey.shade200,
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
          ),
        );
      },
    );
  }
}
