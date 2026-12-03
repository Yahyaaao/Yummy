import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_first/data/dish_options.dart';
import 'package:my_first/data/favorites.dart';
import 'package:my_first/pages/booking/reservation_page.dart';
import 'package:my_first/pages/home/dish_sheet.dart';
import 'package:my_first/pages/home/menu_button.dart';
import 'package:my_first/pages/order/checkout_page.dart';
import 'package:my_first/theme/app_colors.dart';
import 'package:my_first/widgets/animations.dart';
import 'package:my_first/widgets/favorite_button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // ✨ ANIMATION CONTROLLERS
  late final AnimationController _glowController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true); // logo glow + banner zoom (breathing)

  late final AnimationController _shimmerController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(); // gold shimmer on the app name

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

  int get cartCount =>
      cart.fold(0, (sum, item) => sum + (item['quantity'] as int));

  // 📂 One category bubble (animated scale, glow and label color)
  Widget _buildCategory({
    required String value,
    required String label,
    ImageProvider? image,
    IconData? icon,
  }) {
    final bool selected = selectedCategory == value;

    return Column(
      children: [
        AnimatedScale(
          scale: selected ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          child: InkWell(
            onTap: () {
              setState(() {
                selectedCategory = value;
              });
            },
            borderRadius: BorderRadius.circular(50),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? lightGold : gold.withValues(alpha: 0.6),
                  width: selected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: gold.withValues(alpha: selected ? 0.45 : 0.0),
                    blurRadius: selected ? 16 : 0,
                    spreadRadius: selected ? 1 : 0,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 27,
                backgroundColor: image == null ? surface : midnight,
                backgroundImage: image,
                child: icon == null ? null : Icon(icon, color: lightGold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: GoogleFonts.poppins(
            color: selected ? lightGold : cream,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          child: Text(label),
        ),
      ],
    );
  }

  // 🎨 COLORS — come from AppColors, so they follow light / dark mode
  // (edit the values in lib/theme/app_colors.dart)
  static Color get midnight => AppColors.midnight; // page background
  static Color get surface => AppColors.surface; // cards / search / chips
  static Color get surfaceDark => AppColors.surfaceDark; // card gradient end
  static Color get gold => AppColors.gold; // main gold
  static Color get lightGold => AppColors.lightGold; // titles / prices
  static Color get cream => AppColors.cream; // main text
  static Color get muted => AppColors.muted; // secondary text
  static Color get border => AppColors.border; // borders

  // 🔍 SEARCH
  final TextEditingController searchController = TextEditingController();
  String searchText = ''; // what the user is typing (drives suggestions)
  String submittedSearch = ''; // the search applied to the dishes grid

  String selectedCategory = 'N';
  int selectedIndex = 0; // bottom navigation
  List<Map<String, dynamic>> cart = [];

  // Apply a search to the grid (from a suggestion or the keyboard button)
  void submitSearch(String query) {
    final String q = query.trim();
    setState(() {
      submittedSearch = q;
      searchText = ''; // hide suggestions
      if (q.isNotEmpty) selectedCategory = 'N'; // search the whole menu
    });
    searchController.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    FocusScope.of(context).unfocus();
  }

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
  Future<void> openReservation() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReservationPage()),
    );
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      searchText = '';
      submittedSearch = '';
    });
    FocusScope.of(context).unfocus();
  }

  // 🍽️ Open the dish sheet (size, extras, quantity) and add the result to the cart
  Future<void> showQuickAdd(Map<String, dynamic> dish) async {
    final item = await showDishSheet(context, dish);
    if (item == null || !mounted) return;

    setState(() {
      // same dish with the same options => just increase the quantity
      final index = cart.indexWhere((c) => c['cartKey'] == item['cartKey']);
      if (index != -1) {
        cart[index]['quantity'] += item['quantity'] as int;
      } else {
        cart.add(item);
      }
    });

    final String options = DishOptions.describe(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${item['quantity']} × ${dish['name']}'
            '${options.isEmpty ? '' : ' ($options)'} added to cart!',
          ),
          backgroundColor: const Color(0xFF245B53),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: AppColors.buttonLight,
            onPressed: openCheckout,
          ),
        ),
      );
  }

  // ❤️ Show only the favorite dishes
  void showFavorites() {
    searchController.clear();
    setState(() {
      searchText = '';
      submittedSearch = '';
      selectedCategory = 'Favorites';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> promoBanners = [
      {
        'title': 'COUSCOUS ROYAL 🇲🇦',
        'subtitle': 'Every Friday • Free Mint Tea!',
        'image': 'assets/images/couscous.jpg',
      },
      {
        'title': 'ITALIAN NIGHT 🇮🇹',
        'subtitle': '25% OFF all Italian dishes tonight!',
        'image': 'assets/images/pizza.jpg',
      },
      {
        'title': 'MOROCCAN MORNING 🇲🇦',
        'subtitle': 'Enjoy 20% OFF on all Moroccan breakfast dishes!',
        'image': 'assets/images/Moroccan/moroccan breakfast.png',
      },
    ];
    // NEW: each dish now has 'rating' and 'time'
    final List<Map<String, dynamic>> Dishes = [
      {
        'name': 'Tagine Meat',
        'categoty': 'Moroccan',
        'Price': '149.00 DH',
        'rating': '4.8',

        'image': 'assets/images/Moroccan/tagine_meat.jpg',
      },
      {
        'name': 'Cheeseburger',
        'categoty': 'American',
        'Price': '72.50 DH',
        'rating': '4.6',
        'image': 'assets/images/American/Cheeseburger.jpg',
      },
      {
        'name': 'Sushi Platter',
        'categoty': 'Asian',
        'Price': '199.00 DH',
        'rating': '4.9',
        'image': 'assets/images/Asian/Sushi.jpg',
      },
      {
        'name': 'Pasta Carbonara',
        'categoty': 'Italian',
        'Price': '120.00 DH',
        'rating': '4.7',
        'image': 'assets/images/Italian/Pasta Carbonara.jpg',
      },
      {
        'name': 'Classic Italian Lasagna',
        'categoty': 'Italian',
        'Price': '109.00 DH',
        'rating': '4.5',
        'image': 'assets/images/Italian/lazania.jpg',
      },

      {
        'name': 'Pizza Margherita',
        'categoty': 'Italian',
        'Price': '79.00 DH',
        'rating': '4.6',
        'image': 'assets/images/Italian/pizzaa.jpg',
      },
      {
        'name': 'Quattro Formaggi Pizza',
        'categoty': 'Italian',
        'Price': '119.00 DH',
        'rating': '4.7',
        'image': 'assets/images/Italian/Quattro Formaggi Pizza.jpg',
      },
      {
        'name': 'Cocktails',
        'categoty': 'Drinks',
        'Price': '32.00 DH',
        'rating': '4.4',
        'image': 'assets/images/Drinks/cocktails.jpg',
      },
      {
        'name': 'Oreo Chocolate Milkshake',
        'categoty': 'Drinks',
        'Price': '27.00 DH',
        'rating': '4.8',
        'image': 'assets/images/Drinks/Oreo chocolate milkshakee.jpg',
      },
      {
        'name': 'Coffee',
        'categoty': 'Drinks',
        'Price': '25.00 DH',
        'rating': '4.5',
        'image': 'assets/images/Drinks/coffie.jpg',
      },
      {
        'name': 'Tea',
        'categoty': 'Drinks',
        'Price': '13.00 DH',
        'rating': '4.3',
        'image': 'assets/images/Drinks/tea.jpg',
      },
      {
        'name': 'Moroccan Harira',
        'categoty': 'Moroccan',
        'Price': '29.00 DH',
        'rating': '4.7',
        'image': 'assets/images/Moroccan/harira.jpg',
      },
      {
        'name': 'Royal Chicken Pastilla',
        'categoty': 'Moroccan',
        'Price': '119.00 DH',
        'rating': '4.8',
        'image': 'assets/images/Moroccan/pastilla.png',
      },
      {
        'name': 'Traditional Moroccan Breakfast',
        'categoty': 'Moroccan',
        'Price': '59.00 DH',
        'rating': '4.6',
        'image': 'assets/images/Moroccan/moroccan breakfast.png',
      },

      {
        'name': 'Crispy Fried Chicken',
        'categoty': 'American',
        'Price': '89.00 DH',
        'rating': '4.5',
        'image': 'assets/images/American/Crispy Fried Chicken.jpg',
      },
      {
        'name': 'Classic American Hot Dog',
        'categoty': 'American',
        'Price': '49.00 DH',
        'rating': '4.3',
        'image': 'assets/images/American/hotdog.jpg',
      },
      {
        'name': 'Texas BBQ Ribs',
        'categoty': 'American',
        'Price': '159.00 DH',
        'rating': '4.9',
        'image': 'assets/images/American/Texas BBQ Ribs.jpg',
      },
      {
        'name': 'Crispy Shrimp Tempura',
        'categoty': 'Asian',
        'Price': '119.00 DH',
        'rating': '4.6',
        'image': 'assets/images/Asian/Crispy Shrimp Tempura.jpg',
      },
      {
        'name': 'Pan-Fried Dumplings',
        'categoty': 'Asian',
        'Price': '89.00 DH',
        'rating': '4.5',
        'image': 'assets/images/Asian/idk.jpg',
      },
      {
        'name': 'Japanese Chicken Ramen',
        'categoty': 'Asian',
        'Price': '99.00 DH',
        'rating': '4.7',
        'image': 'assets/images/Asian/Japanese Chicken Ramen.jpg',
      },
    ];
    // 🔍 Suggestions: only dishes that exist in the menu
    final String typed = searchText.trim().toLowerCase();
    final List<Map<String, dynamic>> suggestions = typed.isEmpty
        ? []
        : Dishes.where((dish) {
            final name = (dish['name'] as String).toLowerCase();
            final category = (dish['categoty'] as String).toLowerCase();
            return name.contains(typed) || category.contains(typed);
          }).take(6).toList();

    // Grid = selected category + submitted search
    final String query = submittedSearch.toLowerCase();
    final filteredDishes = Dishes.where((dish) {
      final bool categoryOk = switch (selectedCategory) {
        'N' => true,
        'Favorites' => Favorites.contains(dish['name'] as String),
        _ => dish['categoty'] == selectedCategory,
      };
      final bool searchOk =
          query.isEmpty ||
          (dish['name'] as String).toLowerCase().contains(query) ||
          (dish['categoty'] as String).toLowerCase().contains(query);
      return categoryOk && searchOk;
    }).toList();
    return Scaffold(
      backgroundColor: midnight,

      // NEW: Bottom Navigation (no new pages, only the selected icon changes)
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surfaceDark,
          border: Border(top: BorderSide(color: gold.withValues(alpha: 0.25))),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            if (index == 1) {
              openCheckout(); // Cart
            } else if (index == 2) {
              openReservation(); // Bookings
            } else {
              setState(() {
                selectedIndex = index;
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: lightGold,
          unselectedItemColor: muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              // Bounces every time the cart count changes
              icon: TweenAnimationBuilder<double>(
                key: ValueKey(cartCount),
                tween: Tween(begin: cartCount == 0 ? 1.0 : 1.5, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Badge(
                  isLabelVisible: cartCount > 0,
                  backgroundColor: gold,
                  textColor: AppColors.onGold,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
              label: 'Cart',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.event_seat_outlined),
              label: 'Bookings',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                delayMs: 0,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0, top: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          // 🍽️ LOGO (breathing gold glow)
                          AnimatedBuilder(
                            animation: _glowController,
                            builder: (context, child) {
                              final double t = Curves.easeInOut.transform(
                                _glowController.value,
                              );
                              return Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,

                                  // Luxury Dark Gradient
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [surface, surfaceDark],
                                  ),

                                  // Gold Border
                                  border: Border.all(color: gold, width: 1.5),

                                  // Pulsing Gold Glow
                                  boxShadow: [
                                    BoxShadow(
                                      color: gold.withValues(
                                        alpha: 0.15 + 0.35 * t,
                                      ),
                                      blurRadius: 10 + 14 * t,
                                      spreadRadius: 1 + 2 * t,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: child,
                              );
                            },
                            child: Icon(
                              Icons.restaurant_menu_rounded,
                              size: 24,
                              color: lightGold,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // ✨ APP NAME (gold shimmer sweeping across)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedBuilder(
                                animation: _shimmerController,
                                builder: (context, child) {
                                  // moves the light band from left (-0.3) to right (1.3)
                                  final double p =
                                      -0.3 + 1.6 * _shimmerController.value;
                                  return ShaderMask(
                                    blendMode: BlendMode.srcIn,
                                    shaderCallback: (bounds) => LinearGradient(
                                      colors: [
                                        lightGold,
                                        Colors.white,
                                        lightGold,
                                      ],
                                      stops: [
                                        (p - 0.15).clamp(0.0, 1.0),
                                        p.clamp(0.0, 1.0),
                                        (p + 0.15).clamp(0.0, 1.0),
                                      ],
                                    ).createShader(bounds),
                                    child: child,
                                  );
                                },
                                child: Text(
                                  'GOURMET ELITE',
                                  style: TextStyle(
                                    color: lightGold,
                                    fontSize: 16,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 4),

                              const Text(
                                'FINE DINING EXPERIENCE',
                                style: TextStyle(
                                  color: Color(0xFFB8A98A),
                                  fontSize: 8,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 55),
                      Padding(
                        padding: const EdgeInsets.only(right: 15),
                        child: MenuButton(
                          cartCount: cartCount,
                          onOpenCart: openCheckout,
                          onBookTable: openReservation,
                          onShowFavorites: showFavorites,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delayMs: 120,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),

                      // Soft Gold Glow
                      boxShadow: [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.1),
                          blurRadius: 18,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),

                    child: TextField(
                      controller: searchController,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                        color: cream,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),

                      cursorColor: lightGold,

                      // Typing => show menu suggestions
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                          // field emptied => show the whole menu again
                          if (value.trim().isEmpty) submittedSearch = '';
                        });
                      },

                      // Keyboard "search" button => filter the grid
                      onSubmitted: submitSearch,

                      decoration: InputDecoration(
                        hintText: 'Discover your favorite dish...',
                        hintStyle: TextStyle(color: muted, fontSize: 14),

                        // Background
                        filled: true,
                        fillColor: surface,

                        // Gold Search Icon
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: lightGold,
                          size: 25,
                        ),

                        // ✕ Clear button (only when there is text)
                        suffixIcon: searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: clearSearch,
                                icon: Icon(Icons.close_rounded, color: muted),
                              ),

                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),

                        // Default Border
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: border, width: 1),
                        ),

                        // Gold Border on Focus
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: lightGold, width: 1.8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Suggestions smoothly expand / collapse
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: typed.isEmpty
                    ? const SizedBox(width: double.infinity)
                    : Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: gold.withValues(alpha: 0.3),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: suggestions.isEmpty
                            // Nothing in the menu matches
                            ? Padding(
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      color: muted,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'No dish called "${searchText.trim()}" on our menu',
                                        style: GoogleFonts.poppins(
                                          color: muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: suggestions.length,
                                itemBuilder: (context, index) {
                                  final dish = suggestions[index];
                                  return FadeSlideIn(
                                    key: ValueKey(dish['name']),
                                    delayMs: index * 40,
                                    offset: const Offset(-24, 0),
                                    child: ListTile(
                                      // dish photo
                                      leading: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(
                                          dish['image'] as String,
                                          width: 46,
                                          height: 46,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      title: Text(
                                        dish['name'] as String,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: cream,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        dish['categoty'] as String,
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      trailing: Text(
                                        dish['Price'] as String,
                                        style: GoogleFonts.poppins(
                                          color: lightGold,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onTap: () =>
                                          submitSearch(dish['name'] as String),
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
              const SizedBox(height: 20),

              // 📂 CATEGORIES (animated selection)
              FadeSlideIn(
                delayMs: 240,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6, // room for the selected bubble to grow
                  ),
                  child: Row(
                    children: [
                      _buildCategory(
                        value: 'N',
                        label: 'View All',
                        icon: Icons.grid_view_rounded,
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'Favorites',
                        label: 'Favorites',
                        icon: Icons.favorite_rounded,
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'Italian',
                        label: 'Italian',
                        image: const AssetImage(
                          'assets/images/pizza_slice.png',
                        ),
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'Moroccan',
                        label: 'Moroccan',
                        image: const AssetImage('assets/images/tagine.png'),
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'American',
                        label: 'American',
                        image: const AssetImage(
                          'assets/images/American/Cheeseburger.jpg',
                        ),
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'Asian',
                        label: 'Asian',
                        image: const AssetImage(
                          'assets/images/sushi_without.png',
                        ),
                      ),
                      const SizedBox(width: 25),
                      _buildCategory(
                        value: 'Drinks',
                        label: 'Drinks',
                        image: const AssetImage(
                          'assets/images/Drinks/drink_without.png',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delayMs: 360,
                child: CarouselSlider(
                  options: CarouselOptions(
                    height: 200,
                    autoPlay: true,
                    viewportFraction: 0.92,
                    enlargeCenterPage: false,
                    autoPlayCurve: Curves.easeInOutCubic,
                    autoPlayAnimationDuration: const Duration(
                      milliseconds: 900,
                    ),
                  ),
                  items: promoBanners.map((promo) {
                    // space between the banners (8 px on each side)
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          width: double.infinity,
                          child: Stack(
                            children: [
                              // 1. Background Image (slow "Ken Burns" zoom)
                              Positioned.fill(
                                child: AnimatedBuilder(
                                  animation: _glowController,
                                  builder: (context, child) => Transform.scale(
                                    scale:
                                        1.0 +
                                        0.07 *
                                            Curves.easeInOut.transform(
                                              _glowController.value,
                                            ),
                                    child: child,
                                  ),
                                  child: Image.asset(
                                    promo['image']!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),

                              // 2. Dark Gradient (STRONGER now)
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.92),
                                        Colors.black.withValues(alpha: 0.6),
                                        Colors.black.withValues(alpha: 0.05),
                                      ],
                                      stops: const [0.0, 0.55, 1.0],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                  ),
                                ),
                              ),

                              // 3. Texts + Button
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  16,
                                  80,
                                  16,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      promo['title']!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        height: 1.2,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      promo['subtitle']!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFF0F0F0),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.buttonLight,
                                            AppColors.buttonMid,
                                            AppColors.buttonDark,
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: gold.withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          openCheckout();
                                        },

                                        label: const Text(
                                          'Order Now',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: const Color(
                                            0xFF0D1117,
                                          ),
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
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
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              //  TITLE + "Book a Table" (one button for everything)
              FadeSlideIn(
                delayMs: 480,
                child: Padding(
                  padding: const EdgeInsets.only(left: 18.0, right: 14.0),
                  child: Row(
                    children: [
                      // Gold Line
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [lightGold, gold],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Title
                      Expanded(
                        child: Text(
                          submittedSearch.isNotEmpty
                              ? 'Results (${filteredDishes.length})'
                              : selectedCategory == 'Favorites'
                              ? 'My Favorites'
                              : 'Popular Dishes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cream,
                            fontSize: 23,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // NEW: global Book a Table button
                      PressableScale(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            openReservation();
                          },
                          icon: const Icon(Icons.event_seat_rounded, size: 16),
                          label: Text(
                            'Book a Table',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: lightGold,
                            side: BorderSide(color: gold, width: 1),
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
                ),
              ),
              const SizedBox(height: 10),

              // Empty state: no favorites yet
              if (filteredDishes.isEmpty &&
                  selectedCategory == 'Favorites' &&
                  submittedSearch.isEmpty)
                FadeSlideIn(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.favorite_border_rounded,
                            color: Color(0xFFFF4D67),
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No favorites yet',
                            style: GoogleFonts.poppins(
                              color: cream,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap ♡ on a dish to save it here',
                            style: GoogleFonts.poppins(
                              color: muted,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => selectedCategory = 'N'),
                            child: Text(
                              'Browse the menu',
                              style: TextStyle(color: lightGold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              // Empty state when the search finds nothing
              else if (filteredDishes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.search_off_rounded, color: muted, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'No dishes found',
                          style: GoogleFonts.poppins(
                            color: cream,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: clearSearch,
                          child: Text(
                            'Show full menu',
                            style: TextStyle(color: lightGold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: GridView.builder(
                  // New key per category/search => cards replay their entrance
                  key: ValueKey('$selectedCategory|$submittedSearch'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 285, // was 350 (cards are shorter now)
                  ),

                  itemCount: filteredDishes.length,

                  itemBuilder: (context, index) {
                    final dish = filteredDishes[index];

                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      // stagger (capped so long lists don't wait forever)
                      duration: Duration(
                        milliseconds: 500 + (index < 8 ? index : 8) * 90,
                      ),
                      curve: Curves.easeOutCubic,

                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 40 * (1 - value)),
                            child: Transform.scale(
                              scale: 0.9 + 0.1 * value,
                              child: child,
                            ),
                          ),
                        );
                      },

                      child: Container(
                        clipBehavior: Clip.antiAlias,

                        decoration: BoxDecoration(
                          // subtle gradient instead of a flat color
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [surface, surfaceDark],
                          ),
                          borderRadius: BorderRadius.circular(20),

                          border: Border.all(
                            color: gold.withValues(alpha: 0.3),
                            width: 1,
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. IMAGE + ❤️ favorite button
                            SizedBox(
                              height: 135,
                              width: double.infinity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    dish['image'] as String,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: FavoriteButton(
                                      dishName: dish['name'] as String,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 2. NAME
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                              child: Text(
                                dish['name'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: cream,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // 3. CATEGORY
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
                              child: Text(
                                dish['categoty'] as String,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // 4. NEW: RATING + TIME
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: lightGold,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    dish['rating'] as String,
                                    style: TextStyle(
                                      color: cream,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                            const Spacer(),

                            // 5. PRICE + "+" BUTTON (replaces Order Now / OR / Book a Table)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 10, 12),
                              child: Row(
                                children: [
                                  //  PRICE
                                  Expanded(
                                    child: Text(
                                      dish['Price'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        color: lightGold,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),

                                  //  LUXURY ADD BUTTON (squishes on press)
                                  PressableScale(
                                    pressedScale: 0.82,
                                    child: Container(
                                      width: 37,
                                      height: 37,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFFFFE6A3),
                                            Color(0xFFE5A93C),
                                            Color(0xFFC58B2A),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(
                                            0xFFFFE6A3,
                                          ).withValues(alpha: 0.6),
                                          width: 1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFFE5A93C,
                                            ).withValues(alpha: 0.25),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          onTap: () {
                                            // Open Quick Add Bottom Sheet
                                            showQuickAdd(dish);
                                          },
                                          child: const Center(
                                            child: Icon(
                                              Icons.add_rounded,
                                              color: Color(0xFF0D1117),
                                              size: 27,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/*bjbjuuguu hhhiig nbbiihib bvdhhd bhhfi bbkshur bghir bjb * */
