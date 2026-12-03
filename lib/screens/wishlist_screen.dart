import 'package:flutter/material.dart';
import '../../models/cart_model.dart';
import '../../models/wishlist_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/product_card.dart';
import 'product_details_screen.dart';

/// Page 14 — Wishlist, backed by Supabase via WishlistModel.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: WishlistModel.instance,
      builder: (context, _) {
        final wishlist = WishlistModel.instance.products;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: const Text(
              'Wishlist',
              style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w700),
            ),
          ),
          body: wishlist.isEmpty
              ? Center(
                  child: Text('Your wishlist is empty', style: AppTextStyles.body),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: wishlist.length,
                  itemBuilder: (context, index) {
                    final product = wishlist[index];
                    return ProductCard(
                      product: product,
                      isFavorite: true,
                      onFavoriteToggle: () => WishlistModel.instance.remove(product),
                      onAddToCart: () {
                        CartModel.instance.addItem(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.name} added to cart'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(product: product),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}