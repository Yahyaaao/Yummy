import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 🎨 COLORS (change them here, they apply everywhere)
  static const Color midnight = Color(0xFF0D0F14); // page background
  static const Color surface = Color(0xFF1B2433); // cards / search / chips
  static const Color surfaceDark = Color(0xFF131A26); // card gradient end
  static const Color gold = Color(0xFFE5A93C); // main gold
  static const Color lightGold = Color(
    0xFFFFD77A,
  ); // light gold (titles/prices)
  static const Color cream = Color(0xFFF8F4EA); // main text
  static const Color muted = Color(0xFFA9B2C0); // secondary text
  static const Color border = Color(0xFF2F3B4F); // borders

  String searchText = '';
  String submittedSearch = '';
  String selectedCategory = 'N';
  int selectedIndex = 0; // bottom navigation
  List<Map<String, dynamic>> cart = [];

  List<String> restaurant = [
    'Pizza',
    'Pasta',
    'Lasagna',
    'Risotto',
    'Margherita Pizza',
    // Moroccan
    'Tagine',
    'Couscous',
    'Pastilla',
    'Harira',
    'Rfissa',
    'Tanjia',
    // American
    'Burger',
    'Hot Dog',
    'Fried Chicken',
    'BBQ Ribs',
    'Mac and Cheese',
    'Pancakes',
    // Asian
    'Sushi',
    'Ramen',
    'Noodles',
    'Pad Thai',
    'Dumplings',
    'Fried Rice',
    // Drinks
    'Coffee',
    'Tea',
    'Orange Juice',
    'Milkshake',
    'Smoothie',
    'Lemonade',
  ];
  void showQuickAdd(Map<String, dynamic> dish) {
    int quantity = 1;

    final double price = double.parse(
      (dish['Price'] as String).replaceAll('DH', '').trim(),
    );

    // Replace your old showModalBottomSheet(...) with this one.
    // Same variables as before: dish, quantity, price, cart, setState.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(255, 29, 29, 29),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),

      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // GOLD LINE
                    Container(
                      width: 45,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5A93C),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // IMAGE + CLOSE BUTTON
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            dish['image'] as String,
                            height: 210,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),

                        Positioned(
                          top: 10,
                          right: 10,
                          child: IconButton(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                            ),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // DISH NAME
                    Text(
                      dish['name'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // CATEGORY
                    Text(
                      dish['categoty'] as String,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFB0B8C4),
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5A93C),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFE5A93C,
                            ).withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // PRICE + QUANTITY
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Price',
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),

                            Text(
                              dish['Price'] as String,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFFD77A),
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF111820),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: const Color(0xFFE5A93C)),
                          ),

                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  if (quantity > 1) {
                                    setModalState(() {
                                      quantity--;
                                    });
                                  }
                                },
                                icon: const Icon(
                                  Icons.remove,
                                  color: Color(0xFFFFD77A),
                                ),
                              ),

                              Text(
                                '$quantity',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  setModalState(() {
                                    quantity++;
                                  });
                                },
                                icon: const Icon(
                                  Icons.add,
                                  color: Color(0xFFFFD77A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // ADD TO CART
                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            final index = cart.indexWhere(
                              (item) => item['name'] == dish['name'],
                            );

                            if (index != -1) {
                              cart[index]['quantity'] += quantity;
                            } else {
                              cart.add({...dish, 'quantity': quantity});
                            }
                          });

                          Navigator.pop(sheetContext);

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '$quantity × ${dish['name']} added to cart!',
                              ),
                              backgroundColor: const Color(0xFF245B53),
                            ),
                          );
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5A93C),
                          foregroundColor: const Color(0xFF0D1117),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),

                        child: Text(
                          'ADD TO CART • ${(price * quantity).toStringAsFixed(2)} DH',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> suggestions = restaurant
        .where(
          (restaurant) =>
              restaurant.toLowerCase().contains(searchText.toLowerCase()),
        )
        .toList();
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
    final filteredDishes = Dishes.where((dish) {
      return selectedCategory == 'N' || dish['categoty'] == selectedCategory;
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
            setState(() {
              selectedIndex = index;
            });
            // Navigate to the page later
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: lightGold,
          unselectedItemColor: muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_seat_outlined),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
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
              Padding(
                padding: const EdgeInsets.only(left: 20.0, top: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // 🍽️ LOGO
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            // Luxury Dark Gradient
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF303846), midnight],
                            ),

                            // Gold Border
                            border: Border.all(color: gold, width: 1.5),

                            // Soft Gold Glow
                            boxShadow: [
                              BoxShadow(
                                color: gold.withValues(alpha: 0.2),
                                blurRadius: 15,
                                spreadRadius: 1,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),

                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 24,
                            color: lightGold,
                          ),
                        ),

                        const SizedBox(width: 12),

                        // ✨ APP NAME
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'GOURMET ELITE',
                              style: TextStyle(
                                color: lightGold,
                                fontSize: 16,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.bold,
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
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          // Luxury Dark Gradient
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF303846), midnight],
                          ),

                          // Gold Border
                          border: Border.all(color: gold, width: 1.5),

                          // Soft Gold Glow
                          boxShadow: [
                            BoxShadow(
                              color: gold.withValues(alpha: 0.2),
                              blurRadius: 15,
                              spreadRadius: 1,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),

                        child: Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,

                          child: InkWell(
                            onTap: () {
                              // Navigate to Profile Page
                            },

                            child: const Center(
                              child: Icon(
                                Icons.menu,
                                color: lightGold,
                                size: 25,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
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
                    style: const TextStyle(
                      color: cream,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),

                    cursorColor: lightGold,

                    // Search logic
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },

                    decoration: InputDecoration(
                      hintText: 'Discover your favorite dish...',
                      hintStyle: const TextStyle(color: muted, fontSize: 14),

                      // Background
                      filled: true,
                      fillColor: surface,

                      // Gold Search Icon
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: lightGold,
                        size: 25,
                      ),

                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 16,
                      ),

                      // Default Border
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: border, width: 1),
                      ),

                      // Gold Border on Focus
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: lightGold,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (searchText.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: suggestions.length,

                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.restaurant, color: gold),

                      title: Text(
                        suggestions[index],
                        style: const TextStyle(color: Colors.white),
                      ),

                      onTap: () {
                        setState(() {
                          searchText = '';
                          submittedSearch = suggestions[index];
                        });

                        FocusScope.of(context).unfocus();
                      },
                    );
                  },
                ),
              SizedBox(height: 20),

              // 📂 CATEGORIES (padding fixed + "View All" moved to the end)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'N';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'N'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'N' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: surface,
                              child: Icon(
                                Icons.grid_view_rounded,
                                color: lightGold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'View All',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'N' ? lightGold : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 25),
                    // 🍕 ITALIAN
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'Italian';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'Italian'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'Italian' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: midnight,
                              backgroundImage: AssetImage(
                                'assets/images/pizza_slice.png',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Italian',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'Italian'
                                ? lightGold
                                : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 25),

                    // 🍲 MOROCCAN
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'Moroccan';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'Moroccan'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'Moroccan' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: midnight,
                              backgroundImage: AssetImage(
                                'assets/images/tagine.png',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Moroccan',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'Moroccan'
                                ? lightGold
                                : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 25),

                    // 🍔 AMERICAN
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'American';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'American'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'American' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: midnight,
                              backgroundImage: AssetImage(
                                'assets/images/American/Cheeseburger.jpg',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'American',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'American'
                                ? lightGold
                                : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 25),

                    // 🍣 ASIAN
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'Asian';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'Asian'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'Asian' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: midnight,
                              backgroundImage: AssetImage(
                                'assets/images/sushi_without.png',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Asian',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'Asian'
                                ? lightGold
                                : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 25),

                    // 🥤 DRINKS
                    Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = 'Drinks';
                            });
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedCategory == 'Drinks'
                                    ? lightGold
                                    : gold.withValues(alpha: 0.6),
                                width: selectedCategory == 'Drinks' ? 3 : 2,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 27,
                              backgroundColor: midnight,
                              backgroundImage: AssetImage(
                                'assets/images/Drinks/drink_without.png',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Drinks',
                          style: GoogleFonts.poppins(
                            color: selectedCategory == 'Drinks'
                                ? lightGold
                                : cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    // 🔲 VIEW ALL (now at the end, same shape as the others)
                  ],
                ),
              ),
              SizedBox(height: 20),
              CarouselSlider(
                options: CarouselOptions(
                  height: 200,
                  autoPlay: true,
                  viewportFraction: 0.95,
                  enlargeCenterPage: false,
                ),
                items: promoBanners.map((promo) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: Stack(
                        children: [
                          // 1. Background Image
                          Positioned.fill(
                            child: Image.asset(
                              promo['image']!,
                              fit: BoxFit.cover,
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
                            padding: const EdgeInsets.fromLTRB(18, 16, 80, 16),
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
                                        lightGold, // Light Gold
                                        gold, // Gold
                                        Color(0xFFC58B2A), // Dark Gold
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
                                      // Order action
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
                                      foregroundColor: const Color(0xFF0D1117),
                                      shadowColor: Colors.transparent,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 12,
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
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // 🏷️ TITLE + "Book a Table" (one button for everything)
              Padding(
                padding: const EdgeInsets.only(left: 18.0, right: 14.0),
                child: Row(
                  children: [
                    // Gold Line
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [lightGold, gold],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Title
                    const Expanded(
                      child: Text(
                        'Popular Dishes',
                        style: TextStyle(
                          color: cream,
                          fontSize: 23,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // NEW: global Book a Table button
                    OutlinedButton.icon(
                      onPressed: () {
                        // Book a table action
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
                        side: const BorderSide(color: gold, width: 1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: GridView.builder(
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
                      duration: Duration(milliseconds: 450 + index * 90),
                      curve: Curves.easeOutCubic,

                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: child,
                          ),
                        );
                      },

                      child: Container(
                        clipBehavior: Clip.antiAlias,

                        decoration: BoxDecoration(
                          // subtle gradient instead of a flat color
                          gradient: const LinearGradient(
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
                            // 1. IMAGE
                            SizedBox(
                              height: 135,
                              width: double.infinity,
                              child: Image.asset(
                                dish['image'] as String,
                                fit: BoxFit.cover,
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
                                style: const TextStyle(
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
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: lightGold,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    dish['rating'] as String,
                                    style: const TextStyle(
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
                                  // 💰 PRICE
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

                                  // ✨ LUXURY ADD BUTTON
                                  Container(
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
                                        borderRadius: BorderRadius.circular(14),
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
