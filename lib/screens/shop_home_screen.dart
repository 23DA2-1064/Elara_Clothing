import 'package:flutter/material.dart';
import 'dart:async';
import '../core/app_colors.dart';
import '../core/wishlist_manager.dart';
import '../core/cart_manager.dart';
import '../models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'product_details_screen.dart';
import 'categories_screen.dart';
import 'search_screen.dart';
import 'package:share_plus/share_plus.dart';
import '../core/share_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<String> _heroImages = [
    'assets/images/Women_Style/tops/51.jpg',
    'assets/images/Men_Fashion/shirts/28.jpg',
    'assets/images/Kids&Baby/new_born/129.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < _heroImages.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });

    _checkAndSeedFirestore();
  }

  Future<void> _checkAndSeedFirestore() async {
    try {
      final firestore = FirebaseFirestore.instance;

      final existingProducts = await firestore.collection('products').get();

      bool needsSeeding = false;
      if (existingProducts.docs.isEmpty) {
        needsSeeding = true;
      } else {
        // Check if the first product has a branded name. If not, re-seed.
        final firstDoc = existingProducts.docs.first.data();
        final String name = firstDoc['name']?.toString() ?? '';
        if (!name.contains('Elara') &&
            !name.contains('Urban') &&
            !name.contains('Premium')) {
          needsSeeding = true;
        }
      }

      if (needsSeeding) {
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
            final brandedName = _generateBrandedName(
              category,
              subCategory,
              count,
            );

            final product = Product(
              id: docRef.id,
              name: brandedName,
              description:
                  'Premium quality $subCategory from the $category collection. Designed for comfort and style.',
              price: 24.99 + (count % 15) * 8.5,
              imageUrl: path,
              category: category,
              subCategory: subCategory,
            );

            await docRef.set(product.toMap());
            count++;
          }
        }
        debugPrint('Successfully re-seeded $count branded products!');
      }
    } catch (e) {
      debugPrint('Auto-seed error: $e');
    }
  }

  String _generateBrandedName(String category, String subCategory, int index) {
    final List<String> brands = [
      'Elara',
      'Urban',
      'Classic',
      'Luxe',
      'Aura',
      'Nomad',
      'Vogue',
      'Zenith',
    ];
    final List<String> styles = [
      'Premium',
      'Slim Fit',
      'Oversized',
      'Vintage',
      'Modern',
      'Essential',
      'Heritage',
      'Signature',
    ];

    final String brand = brands[index % brands.length];
    final String style = styles[(index ~/ brands.length) % styles.length];

    // Normalize subCategory for naming (e.g. "t-shirts" -> "T-Shirt")
    String displaySub = subCategory
        .split(' ')
        .map(
          (s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '',
        )
        .join(' ');
    if (displaySub.endsWith('s')) {
      displaySub = displaySub.substring(0, displaySub.length - 1);
    }

    return '$brand $style $displaySub';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildFlashSaleBanner(),
              const SizedBox(height: 16),
              _buildSectionHeader(
                context,
                'categories'.tr(),
                'See All',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoriesScreen(),
                    ),
                  );
                },
              ),
              _buildCategoriesGrid(context),
              _buildSectionHeader(
                context,
                'top_products'.tr(),
                null,
                null,
              ),
              _buildTopProductsList(),
              _buildSectionHeader(
                context,
                'new_items'.tr(),
                'View All',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoriesScreen(),
                    ),
                  );
                },
              ),
              _buildNewItemsList(context),
              _buildSectionHeader(
                context,
                'most_popular'.tr(),
                'View All',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoriesScreen(),
                    ),
                  );
                },
              ),
              _buildMostPopularGrid(context),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Row(
        children: [
          Text(
            'Elara Clothing',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : const Color(0xFFE8E8E0),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Icon(Icons.search, color: Colors.grey, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'search'.tr(),
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlashSaleBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFFF19EBE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
              });
            },
            itemCount: _heroImages.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _safeNetworkImage(
                      _heroImages[index],
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Flash Sale',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Up to ${50 + (index * 10)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: List.generate(
                            _heroImages.length,
                            (i) => Container(
                              width: i == _currentPage ? 30 : 8,
                              height: 8,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: i == _currentPage
                                    ? const Color(0xFF7A6B90)
                                    : Colors.white.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    String? actionText,
    VoidCallback? onAction,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          if (actionText != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(
                    actionText,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
        children: [
          _buildCategoryCard(
            context,
            'Men Fashion',
            [
              'assets/images/Men_Fashion/jackets/1.webp',
              'assets/images/Men_Fashion/jackets/2.png',
              'assets/images/Men_Fashion/jackets/3.webp',
              'assets/images/Men_Fashion/jackets/4.png',
            ],
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const CategoriesScreen(initialCategory: 'Men Fashion'),
                ),
              );
            },
          ),
          _buildCategoryCard(
            context,
            'Women Style',
            [
              'assets/images/Women_Style/jackets/105.jpg',
              'assets/images/Women_Style/jackets/106.jpg',
              'assets/images/Women_Style/jackets/107.jpg',
              'assets/images/Women_Style/jackets/108.jpg',
            ],
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const CategoriesScreen(initialCategory: 'Women Style'),
                ),
              );
            },
          ),
          _buildCategoryCard(
            context,
            'Kids & Baby',
            [
              'assets/images/Kids&Baby/new_born/129.jpg',
              'assets/images/Kids&Baby/new_born/130.jpg',
              'assets/images/Kids&Baby/new_born/131.jpg',
              'assets/images/Kids&Baby/new_born/132.jpg',
            ],
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const CategoriesScreen(initialCategory: 'Kids & Baby'),
                ),
              );
            },
          ),
          _buildCategoryCard(
            context,
            'Accessories',
            [
              'assets/images/Accessories/bracelets/143.jpg',
              'assets/images/Accessories/bracelets/144.jpg',
              'assets/images/Accessories/bracelets/145.jpg',
              'assets/images/Accessories/bracelets/146.jpg',
            ],
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const CategoriesScreen(initialCategory: 'Accessories'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    String name,
    List<String> images,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _safeNetworkImage(images[index], fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProductsList() {
    final topProductThumbs = [
      'assets/images/Accessories/bracelets/143.jpg',
      'assets/images/Women_Style/tops/52.jpg',
      'assets/images/Men_Fashion/t-shirts/100.jpg',
      'assets/images/Kids&Baby/new_born/130.jpg',
      'assets/images/Women_Style/tops/53.jpg',
      'assets/images/Men_Fashion/shirts/28.jpg',
      'assets/images/Accessories/bracelets/144.jpg',
    ];

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: topProductThumbs.length,
        itemBuilder: (context, index) => Container(
          width: 60,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: ClipOval(
            child: _safeNetworkImage(
              topProductThumbs[index],
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewItemsList(BuildContext context) {
    final List<Product> newItems = [
      Product(
        id: 'new_1',
        name: 'Premium Cotton Men\'s Shirt',
        price: 37.00,
        imageUrl: 'assets/images/Men_Fashion/shirts/28.jpg',
        description: 'High-quality cotton shirt for modern men.',
        category: 'Men Fashion',
        subCategory: 'shirts',
      ),
      Product(
        id: 'new_2',
        name: 'Casual Summer Women Dress',
        price: 45.00,
        imageUrl: 'assets/images/Women_Style/tops/55.jpg',
        description: 'Lightweight summer dress for every occasion.',
        category: 'Women Style',
        subCategory: 'tops',
      ),
      Product(
        id: 'new_3',
        name: 'Kids Playful Denim Set',
        price: 29.00,
        imageUrl: 'assets/images/Kids&Baby/t-shirts/116.jpg',
        description: 'Durable and fun denim set for children.',
        category: 'Kids & Baby',
        subCategory: 't-shirts',
      ),
      Product(
        id: 'new_4',
        name: 'Classic Urban Sneakers',
        price: 52.00,
        imageUrl:
            'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=400',
        description: 'Stylish urban sneakers for everyday wear.',
        category: 'Footwear',
        subCategory: 'sneakers',
      ),
      Product(
        id: 'new_5',
        name: 'Elegant Gold Watch',
        price: 120.00,
        imageUrl: 'assets/images/Accessories/bracelets/147.jpg',
        description: 'Timeless elegance for your wrist.',
        category: 'Accessories',
        subCategory: 'watch',
      ),
    ];

    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: newItems.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _buildProductCard(context, newItems[index]),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: SizedBox(
        width: 180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _safeNetworkImage(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Column(
                        children: [
                          StreamBuilder<List<Product>>(
                            stream: WishlistManager.wishlistStream,
                            builder: (context, snapshot) {
                              final wishlist = snapshot.data ?? [];
                              bool isFav = wishlist.any(
                                (p) => p.id == product.id,
                              );
                              return GestureDetector(
                                onTap: () async {
                                  await WishlistManager.toggle(product);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isFav
                                              ? 'Removed from wishlist'
                                              : 'Added to wishlist',
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isFav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isFav ? Colors.red : Colors.grey,
                                    size: 18,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () async {
                              final String text =
                                  "Check out this product on Elara Clothing!\n\n"
                                  "${product.name}\n"
                                  "Price: \$${product.price.toStringAsFixed(2)}\n\n"
                                  "View Product: https://elara-clothing.web.app/product/${product.id}\n\n"
                                  "${product.description}";

                              final imagePath =
                                  await ShareUtils.prepareImageFile(
                                    product.imageUrl,
                                  );

                              if (imagePath != null) {
                                await SharePlus.instance.share(
                                  ShareParams(
                                    files: [XFile(imagePath)],
                                    text: text,
                                    subject: 'Elara Clothing - ${product.name}',
                                  ),
                                );
                              } else {
                                await SharePlus.instance.share(
                                  ShareParams(
                                    text: text,
                                    subject: 'Elara Clothing - ${product.name}',
                                  ),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.share_outlined,
                                size: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2).replaceFirst('.', ',')}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    CartManager.addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} added to cart'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMostPopularGrid(BuildContext context) {
    final List<Product> popularItems = [
      Product(
        id: 'pop_1',
        name: 'Trending Style',
        price: 17.80,
        imageUrl: 'assets/images/Women_Style/tops/51.jpg',
        description: 'Trending now.',
        category: 'Women Style',
        subCategory: 'tops',
      ),
      Product(
        id: 'pop_2',
        name: 'Hot Fashion',
        price: 17.80,
        imageUrl: 'assets/images/Women_Style/tops/52.jpg',
        description: 'Hot arrival.',
        category: 'Women Style',
        subCategory: 'tops',
      ),
      Product(
        id: 'pop_3',
        name: 'New Look',
        price: 17.80,
        imageUrl: 'assets/images/Women_Style/tops/53.jpg',
        description: 'New collection.',
        category: 'Women Style',
        subCategory: 'tops',
      ),
      Product(
        id: 'pop_4',
        name: 'Urban Edge',
        price: 22.50,
        imageUrl: 'assets/images/Women_Style/tops/54.jpg',
        description: 'Urban fashion.',
        category: 'Women Style',
        subCategory: 'tops',
      ),
      Product(
        id: 'pop_5',
        name: 'Street Wear',
        price: 19.99,
        imageUrl: 'assets/images/Men_Fashion/t-shirts/100.jpg',
        description: 'Street style.',
        category: 'Men Fashion',
        subCategory: 't-shirts',
      ),
      Product(
        id: 'pop_6',
        name: 'Denim Classic',
        price: 45.00,
        imageUrl: 'assets/images/Men_Fashion/pants/33.jpg',
        description: 'Classic denim.',
        category: 'Men Fashion',
        subCategory: 'pants',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.65,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: popularItems.length,
      itemBuilder: (context, index) => _buildPopularItem(
        context,
        popularItems[index],
        (4.7 + (index % 3) * 0.1).toStringAsFixed(1),
      ),
    );
  }

  Widget _buildPopularItem(
    BuildContext context,
    Product product,
    String rating,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: _safeNetworkImage(
                  product.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      CartManager.addToCart(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.name} added to cart'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.add_shopping_cart,
                      color: AppColors.primary,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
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
