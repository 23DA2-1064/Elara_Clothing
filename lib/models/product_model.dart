class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final String subCategory;
  final List<String> sizes;
  final List<String> materials;
  final double rating;
  final int reviewsCount;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.subCategory,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.materials = const ['Cotton 95%', 'Nylon 5%'],
    this.rating = 4.5,
    this.reviewsCount = 120,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      subCategory: data['subCategory'] ?? '',
      sizes: List<String>.from(data['sizes'] ?? ['S', 'M', 'L', 'XL']),
      materials: List<String>.from(data['materials'] ?? ['Cotton 95%', 'Nylon 5%']),
      rating: (data['rating'] ?? 4.5).toDouble(),
      reviewsCount: data['reviewsCount'] ?? 120,
    );
  }

  factory Product.fromMap(Map<String, dynamic> data) {
    return Product(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      subCategory: data['subCategory'] ?? '',
      sizes: List<String>.from(data['sizes'] ?? ['S', 'M', 'L', 'XL']),
      materials: List<String>.from(data['materials'] ?? ['Cotton 95%', 'Nylon 5%']),
      rating: (data['rating'] ?? 4.5).toDouble(),
      reviewsCount: data['reviewsCount'] ?? 120,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'subCategory': subCategory,
      'sizes': sizes,
      'materials': materials,
      'rating': rating,
      'reviewsCount': reviewsCount,
    };
  }
}

class Category {
  final String name;
  final String imageUrl;
  final List<String> subCategories;

  Category({
    required this.name,
    required this.imageUrl,
    required this.subCategories,
  });
}

