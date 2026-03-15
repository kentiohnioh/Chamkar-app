import 'dart:io'; // ✅ សំខាន់សម្រាប់អានរូបភាពពី File (Seller Upload)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ecommerce_app/controller/auth_controller.dart';
import 'package:ecommerce_app/controller/cart_controller.dart';
import 'package:ecommerce_app/controller/wishlist_controller.dart';
import 'package:ecommerce_app/view/checkout_screen.dart';
import 'package:intl/intl.dart';

// --- UTILS ---
class CurrencyUtils {
  static String format(double price) {
    final formatter = NumberFormat("#,##0", "en_US");
    if (price >= 1000) {
      return "${formatter.format(price.toInt())} ៛";
    } else {
      int riel = (price * 4000).toInt();
      return "${formatter.format(riel)} ៛";
    }
  }
}

// --- CONTROLLERS ---
class HomeProductController extends GetxController {
  var selectedCategory = 'All'.obs;
  var searchQuery = ''.obs;

  final RxList<Map<String, dynamic>> allProducts = <Map<String, dynamic>>[
    {
      "name": "ស្ពៃក្តោប (Cabbage)",
      "price": 1.50,
      "image": "assets/images/Cabbage.jpg",
      "category": "Vegetables",
      "isApproved": true
    },
    {
      "name": "ប៉េងប៉ោះ (Tomato)",
      "price": 2.00,
      "image": "assets/images/Tomato.jpg",
      "category": "Vegetables",
      "isApproved": true
    },
    {
      "name": "ត្រសក់ (Cucumber)",
      "price": 1.00,
      "image": "assets/images/Cucumer.jpg",
      "category": "Vegetables",
      "isApproved": true
    },
    {
      "name": "ការ៉ុត (Carrot)",
      "price": 1.80,
      "image": "assets/images/carrot.jpg",
      "category": "Vegetables",
      "isApproved": true
    },
    {
      "name": "ផ្លែប៉ោម (Apple)",
      "price": 3.00,
      "image": "assets/images/apple.jpg",
      "category": "Fruits",
      "isApproved": true
    },
    {
      "name": "សាច់គោ (Beef)",
      "price": 35000.0,
      "image": "assets/images/images.jpg",
      "category": "Meat",
      "isApproved": true
    },
  ].obs;

  List<String> get categories => ['All', 'Vegetables', 'Fruits', 'Meat'];

  // Filter យកតែទំនិញណាដែល Admin បាន Approve ប៉ុណ្ណោះ
  List<Map<String, dynamic>> get filteredProducts {
    return allProducts.where((product) {
      bool isApproved = product['isApproved'] == true;
      bool matchCategory = selectedCategory.value == 'All' ||
          product['category'] == selectedCategory.value;
      bool matchSearch = product['name']
          .toLowerCase()
          .contains(searchQuery.value.toLowerCase());
      return isApproved && matchCategory && matchSearch;
    }).toList();
  }

  void changeCategory(String category) => selectedCategory.value = category;
  void search(String query) => searchQuery.value = query;
}

// --- SCREENS ---
class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final CartController cartController = Get.find<CartController>();
  final WishlistController wishlistController = Get.find<WishlistController>();
  final HomeProductController homeController = Get.put(HomeProductController());

  final Color primaryGreen = const Color(0xFF43A047);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),
            _buildMarketplaceTitle(),
            const SizedBox(height: 15),
            _buildCategoryFilter(context),
            const SizedBox(height: 25),
            _buildPromoBanner(),
            const SizedBox(height: 25),
            _buildPopularSection(),
            const SizedBox(height: 10),
            _buildProductGrid(context),
            const SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingCartButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(35), bottomRight: Radius.circular(35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Text(
                      "សួស្តី, ${authController.currentUser.value?.name ?? 'អតិថិជន'} 👋",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold))),
                  const SizedBox(height: 5),
                  const Text("ជួយកសិករខ្មែរ ជួយគាំទ្រដំណាំកូនខ្មែរ",
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 15),
                  const Text("រកទិញបន្លែធម្មជាតិ?",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900)),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: const Icon(Icons.notifications, color: Colors.white),
              )
            ],
          ),
          const SizedBox(height: 25),
          _buildSearchBar(context),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(15)),
      child: TextField(
        onChanged: (value) => homeController.search(value),
        decoration: InputDecoration(
          hintText: "ស្វែងរកបន្លែ, ផ្លែឈើ...",
          hintStyle: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildMarketplaceTitle() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Text("Marketplace",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: homeController.categories.length,
        itemBuilder: (context, index) {
          final category = homeController.categories[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Obx(() {
              bool isSelected =
                  homeController.selectedCategory.value == category;
              return GestureDetector(
                onTap: () => homeController.changeCategory(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryGreen
                        : (isDark ? Colors.grey[800] : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildPopularSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("ទំនិញពេញនិយម",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          TextButton(
              onPressed: () {},
              child: Text("មើលទាំងអស់",
                  style: TextStyle(
                      color: primaryGreen, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 160,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)),
              child: const Text("Fresh From Farm",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            const Text("Get 40% OFF",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final products = homeController.filteredProducts;
      if (products.isEmpty) {
        return const Center(
            child:
                Text("មិនមានទំនិញនេះទេ", style: TextStyle(color: Colors.grey)));
      }

      return GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];

          // ✅ កូដសម្រាប់ញែករូបភាព (Image ពី Project ឬ Image ពី Seller Upload)
          final isAsset = product['image'].toString().startsWith('assets/');

          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          // ✅ បង្ហាញរូបភាពឱ្យត្រូវតាមប្រភេទ
                          child: isAsset
                              ? Image.asset(product["image"],
                                  fit: BoxFit.contain)
                              : Image.file(File(product["image"]),
                                  fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Obx(() => GestureDetector(
                              onTap: () =>
                                  wishlistController.toggleWishlist(product),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    shape: BoxShape.circle),
                                child: Icon(
                                  wishlistController.isFavorite(product['name'])
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 18,
                                  color: wishlistController
                                          .isFavorite(product['name'])
                                      ? Colors.red
                                      : Colors.grey[600],
                                ),
                              ),
                            )),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product["name"],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(CurrencyUtils.format(product["price"]),
                              style: TextStyle(
                                  color: primaryGreen,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14)),
                          GestureDetector(
                            onTap: () {
                              cartController.addToCart(
                                  product["name"],
                                  (product["price"] as num).toDouble(),
                                  product["image"]);
                              Get.snackbar("ជោគជ័យ", "បានដាក់ចូលកន្ត្រក",
                                  snackPosition: SnackPosition.BOTTOM,
                                  duration: 1.seconds);
                            },
                            child: Icon(Icons.add_circle,
                                color: primaryGreen, size: 26),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildFloatingCartButton() {
    return Obx(() {
      if (cartController.cartItems.isEmpty) return const SizedBox.shrink();
      return FloatingActionButton.extended(
        backgroundColor: primaryGreen,
        onPressed: () => Get.to(() => CheckoutScreen()),
        icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
        label: Text(
            "${cartController.cartItems.length} items | ${CurrencyUtils.format(cartController.totalPrice.value)}",
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
      );
    });
  }
}
