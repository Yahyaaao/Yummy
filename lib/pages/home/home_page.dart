import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gourmet_elite/data/favorites.dart';
import 'package:gourmet_elite/data/menu_data.dart';
import 'package:gourmet_elite/l10n/menu_translations.dart';
import 'package:gourmet_elite/models/cart_item.dart';
import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/pages/booking/reservation_page.dart';
import 'package:gourmet_elite/pages/home/widgets/category_list.dart';
import 'package:gourmet_elite/pages/home/widgets/dish_card.dart';
import 'package:gourmet_elite/pages/dish/dish_details_page.dart';
import 'package:gourmet_elite/pages/home/widgets/empty_state.dart';
import 'package:gourmet_elite/pages/home/widgets/home_header.dart';
import 'package:gourmet_elite/pages/home/widgets/home_search.dart';
import 'package:gourmet_elite/pages/home/widgets/menu_button.dart';
import 'package:gourmet_elite/pages/home/widgets/promo_carousel.dart';
import 'package:gourmet_elite/pages/order/checkout_page.dart';
import 'package:gourmet_elite/pages/profile/profile_page.dart';
import 'package:gourmet_elite/theme/app_colors.dart';
import 'package:gourmet_elite/l10n/language_controller.dart';
import 'package:gourmet_elite/widgets/animations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // ✨ ANIMATIONS
  late final AnimationController _glowController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true); // logo glow + banner zoom (breathing)

  late final AnimationController _shimmerController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(); // gold shimmer on the app name
  // 🔍 SEARCH
  final TextEditingController searchController = TextEditingController();
  String searchText = ''; // what the user is typing (drives suggestions)
  String submittedSearch = ''; // the search applied to the dishes grid

  String selectedCategory = allCategory;
  final List<CartItem> cart = [];

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);

  @override
  void initState() {
    super.initState();
    // refresh the grid when a dish is (un)favorited (Favorites view)
    Favorites.names.addListener(_onFavoritesChanged);
  }

  void _onFavoritesChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Favorites.names.removeListener(_onFavoritesChanged);
    _glowController.dispose();
    _shimmerController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // ───────────── search ─────────────

  static bool _matches(Dish dish, String query) =>
      dish.name.toLowerCase().contains(query) ||
      dish.category.toLowerCase().contains(query) ||
      // also match the translated name / category
      trMenu(dish.name).toLowerCase().contains(query) ||
      trMenu(dish.category).toLowerCase().contains(query);

  void onSearchChanged(String value) {
    setState(() {
      searchText = value;
      // field emptied => show the whole menu again
      if (value.trim().isEmpty) submittedSearch = '';
    });
  }

  // Apply a search to the grid (from a suggestion or the keyboard button)
  void submitSearch(String query) {
    final String q = query.trim();
    setState(() {
      submittedSearch = q;
      searchText = ''; // hide suggestions
      if (q.isNotEmpty) selectedCategory = allCategory; // whole menu
    });
    searchController.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    FocusScope.of(context).unfocus();
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      searchText = '';
      submittedSearch = '';
    });
    FocusScope.of(context).unfocus();
  }

  // ❤️ Show only the favorite dishes
  void showFavorites() {
    searchController.clear();
    setState(() {
      searchText = '';
      submittedSearch = '';
      selectedCategory = favoritesCategory;
    });
  }

  // ───────────── navigation ─────────────

  // 🛵 Delivery checkout (uses the same cart list, so changes come back)
  Future<void> openCheckout() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CheckoutPage(cart: cart)),
    );
    if (mounted) setState(() {}); // refresh cart badge
  }

  // 🪑 Table reservation
  Future<void> openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          cartCount: cartCount,
          onOpenCart: openCheckout,
          onShowFavorites: showFavorites,
        ),
      ),
    );
  }

  Future<void> openReservation() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReservationPage()),
    );
  }

  // 🍽️ Open the dish page (size, extras, note, quantity) and add to the cart
  Future<void> addToCart(Dish dish) async {
    final CartItem? item = await openDishDetails(context, dish);
    if (item == null || !mounted) return;

    setState(() {
      // same dish with the same options => just increase the quantity
      final index = cart.indexWhere((c) => c.key == item.key);
      if (index != -1) {
        cart[index].quantity += item.quantity;
      } else {
        cart.add(item);
      }
    });

    final String options = item.optionsLabel;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            t.addedToCart(
              '${item.quantity} × ${trMenu(dish.name)}'
              '${options.isEmpty ? '' : ' ($options)'}',
            ),
          ),
          backgroundColor: const Color(0xFF245B53),
          action: SnackBarAction(
            label: t.viewCart,
            textColor: AppColors.buttonLight,
            onPressed: openCheckout,
          ),
        ),
      );
  }

  // ───────────── page ─────────────

  @override
  Widget build(BuildContext context) {
    // 🔍 Suggestions: only dishes that exist in the menu
    final String typed = searchText.trim().toLowerCase();
    final List<Dish> suggestions = typed.isEmpty
        ? const []
        : menuDishes.where((d) => _matches(d, typed)).take(6).toList();

    // Grid = selected category + submitted search
    final String query = submittedSearch.toLowerCase();
    final List<Dish> filteredDishes = menuDishes.where((dish) {
      final bool categoryOk = switch (selectedCategory) {
        allCategory => true,
        favoritesCategory => Favorites.contains(dish.name),
        _ => dish.category == selectedCategory,
      };
      return categoryOk && (query.isEmpty || _matches(dish, query));
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.midnight,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                child: HomeHeader(
                  glow: _glowController,
                  shimmer: _shimmerController,
                  trailing: MenuButton(
                    cartCount: cartCount,
                    onOpenCart: openCheckout,
                    onBookTable: openReservation,
                    onShowFavorites: showFavorites,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delayMs: 120,
                child: HomeSearchBar(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  onSubmitted: submitSearch,
                  onClear: clearSearch,
                ),
              ),
              SearchSuggestions(
                query: searchText,
                suggestions: suggestions,
                onSelect: (dish) => submitSearch(dish.name),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delayMs: 240,
                child: CategoryList(
                  selected: selectedCategory,
                  onSelected: (c) => setState(() => selectedCategory = c),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delayMs: 360,
                child: PromoCarousel(
                  promos: promos,
                  zoom: _glowController,
                  onOrder: openCheckout,
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delayMs: 480,
                child: _buildTitleRow(filteredDishes.length),
              ),
              const SizedBox(height: 10),
              if (filteredDishes.isEmpty) _buildEmptyState(),
              _buildGrid(filteredDishes),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // "Popular Dishes" / "My Favorites" / "Results (n)" + Book a Table
  Widget _buildTitleRow(int resultCount) {
    final String title = submittedSearch.isNotEmpty
        ? t.results(resultCount)
        : selectedCategory == favoritesCategory
        ? t.myFavorites
        : t.popularDishes;

    return Padding(
      padding: const EdgeInsets.only(left: 18, right: 14),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.lightGold, AppColors.gold],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.cream,
                fontSize: 23,
                letterSpacing: 0.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          PressableScale(
            child: OutlinedButton.icon(
              onPressed: openReservation,
              icon: const Icon(Icons.event_seat_rounded, size: 16),
              label: Text(
                t.bookATable,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.lightGold,
                side: BorderSide(color: AppColors.gold),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    if (selectedCategory == favoritesCategory && submittedSearch.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border_rounded,
        iconColor: const Color(0xFFFF4D67),
        title: t.noFavoritesYet,
        subtitle: t.tapHeartToSave,
        actionLabel: t.browseTheMenu,
        onAction: () => setState(() => selectedCategory = allCategory),
      );
    }
    return EmptyState(
      icon: Icons.search_off_rounded,
      title: t.noDishesFound,
      actionLabel: t.showFullMenu,
      onAction: clearSearch,
    );
  }

  Widget _buildGrid(List<Dish> dishes) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: GridView.builder(
        // new key per category/search => cards replay their entrance
        key: ValueKey('$selectedCategory|$submittedSearch'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          mainAxisExtent: 285,
        ),
        itemCount: dishes.length,
        itemBuilder: (context, index) => DishCard(
          dish: dishes[index],
          index: index,
          onTap: () => addToCart(dishes[index]),
        ),
      ),
    );
  }

  // Home • Cart (bouncing badge) • Bookings • Profile
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border(
          top: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: 0, // Cart and Bookings open their own pages
        onTap: (index) {
          if (index == 1) openCheckout();
          if (index == 2) openReservation();
          if (index == 3) openProfile();
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.lightGold,
        unselectedItemColor: AppColors.muted,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: t.navHome,
          ),
          BottomNavigationBarItem(
            // bounces every time the cart count changes
            icon: TweenAnimationBuilder<double>(
              key: ValueKey(cartCount),
              tween: Tween(begin: cartCount == 0 ? 1.0 : 1.5, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Badge(
                isLabelVisible: cartCount > 0,
                backgroundColor: AppColors.gold,
                textColor: AppColors.onGold,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
            label: t.navCart,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_seat_outlined),
            label: t.navBookings,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: t.navProfile,
          ),
        ],
      ),
    );
  }
}
