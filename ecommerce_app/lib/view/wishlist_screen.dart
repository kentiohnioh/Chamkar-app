import 'dart:io'; // ✅ Add this for File support
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ecommerce_app/controller/wishlist_controller.dart';
import 'package:ecommerce_app/controller/cart_controller.dart';
import 'package:ecommerce_app/view/product_detail_screen.dart';
import 'package:intl/intl.dart';

// Add this utility class to match your home_screen.dart
class CurrencyUtils {
  static String format(double price) {
    final formatter = NumberFormat("#,##0", "en_US");
    if (price >= 1000) {
      return "${formatter.format(price.toInt())} ៛";
    } else {
      // Convert USD to Riel (assuming price is in USD if less than 1000)
      int riel = (price * 4000).toInt();
      return "${formatter.format(riel)} ៛";
    }
  }

  // Alternative if you want to handle both USD and Riel
  static String formatPrice(dynamic price) {
    if (price == null) return "0 ៛";

    double priceValue;
    if (price is int) {
      priceValue = price.toDouble();
    } else if (price is double) {
      priceValue = price;
    } else if (price is String) {
      priceValue = double.tryParse(price) ?? 0.0;
    } else {
      return "0 ៛";
    }

    final formatter = NumberFormat("#,##0", "en_US");

    // If price is small (like 1.5, 2.0), it's probably USD
    if (priceValue < 1000) {
      int riel = (priceValue * 4000).toInt();
      return "${formatter.format(riel)} ៛";
    } else {
      // Price is already in Riel
      return "${formatter.format(priceValue.toInt())} ៛";
    }
  }
}

class WishlistScreen extends StatelessWidget {
  WishlistScreen({super.key});

  final WishlistController wishlistController = Get.find<WishlistController>();
  final CartController cartController = Get.find<CartController>();

  final Color primaryGreen = const Color(0xFF43A047);

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("បញ្ជីចង់បាន (Wishlist)",
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: Obx(() {
        if (wishlistController.wishlistItems.isEmpty) {
          return _buildEmptyWishlist();
        }

        return GridView.builder(
          padding: const EdgeInsets.all(15),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.72,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: wishlistController.wishlistItems.length,
          itemBuilder: (context, index) {
            var product = wishlistController.wishlistItems[index];
            return _buildWishlistCard(context, product, isDark);
          },
        );
      }),
    );
  }

  Widget _buildWishlistCard(
      BuildContext context, Map<String, dynamic> product, bool isDark) {
    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: product)),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: Hero(
                      tag: "wishlist_${product['name']}",
                      child: _buildProductImage(product["image"]),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => wishlistController.toggleWishlist(product),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.favorite,
                            size: 20, color: Colors.red),
                      ),
                    ),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product["name"] ?? "មិនស្គាល់",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Use the same currency formatter as home_screen
                      Text(
                        CurrencyUtils.formatPrice(product["price"]),
                        style: TextStyle(
                            color: primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                      GestureDetector(
                        onTap: () {
                          // Get the price as double for cart
                          double priceValue = 0.0;
                          if (product["price"] is int) {
                            priceValue = (product["price"] as int).toDouble();
                          } else if (product["price"] is double) {
                            priceValue = product["price"];
                          } else if (product["price"] is String) {
                            priceValue =
                                double.tryParse(product["price"]) ?? 0.0;
                          }

                          cartController.addToCart(
                              product["name"] ?? "មិនស្គាល់",
                              priceValue,
                              product["image"] ??
                                  "assets/images/placeholder.png");

                          Get.snackbar(
                            "ជោគជ័យ",
                            "បានដាក់ ${product['name']} ចូលកន្ត្រក",
                            snackPosition: SnackPosition.BOTTOM,
                            duration: 1.seconds,
                            backgroundColor: primaryGreen.withOpacity(0.1),
                            colorText: primaryGreen,
                          );
                        },
                        child: Icon(Icons.add_circle,
                            color: primaryGreen, size: 30),
                      )
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(dynamic imagePath) {
    if (imagePath == null) {
      return Container(
        color: Colors.grey[200],
        child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    }

    String path = imagePath.toString();

    // Check if it's an asset image (starts with 'assets/')
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
          );
        },
      );
    } else {
      // Assume it's a file path from seller upload
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
          );
        },
      );
    }
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(35),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child:
                Icon(Icons.favorite_border, size: 80, color: Colors.grey[400]),
          ),
          const SizedBox(height: 30),
          const Text("មិនទាន់មានទំនិញដែលអ្នកចង់បានទេ",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("ស្វែងរកផលិតផលដែលអ្នកចូលចិត្តនៅទីនេះ!",
              style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              // Navigate to home screen or products
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
              elevation: 0,
            ),
            child: const Text("ទៅទិញទំនិញឥឡូវនេះ",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}
