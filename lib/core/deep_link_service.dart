import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../screens/product_details_screen.dart';

class DeepLinkService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription? _linkSubscription;

  static Future<void> init() async {
    // Check initial link when app starts
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      debugPrint('Error getting initial app link: $e');
    }

    // Listen for incoming links while app is running
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    }, onError: (err) {
      debugPrint('Error in link stream: $err');
    });
  }

  static void _handleDeepLink(Uri uri) {
    debugPrint('Received deep link: $uri');
    
    // Support for:
    // https://elara-clothing.web.app/product/[ID]
    // elara://product/[ID]
    String? productId;

    if (uri.scheme == 'elara') {
      if (uri.host == 'product') {
        productId = uri.pathSegments.first;
      }
    } else if (uri.pathSegments.contains('product')) {
      productId = uri.pathSegments.last;
    }

    if (productId != null) {
      _navigateToProduct(productId);
    }
  }

  static Future<void> _navigateToProduct(String productId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('products').doc(productId).get();
      if (doc.exists) {
        final product = Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
        
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error navigating to product via deep link: $e');
    }
  }

  static void dispose() {
    _linkSubscription?.cancel();
  }
}
