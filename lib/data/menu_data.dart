import 'package:gourmet_elite/models/dish.dart';
import 'package:gourmet_elite/models/promo.dart';

/// 🍽️ All dishes of the restaurant, in the order shown on Home.
/// Add, remove or edit dishes here.
const List<Dish> menuDishes = [
  Dish(
    name: 'Tagine Meat',
    category: 'Moroccan',
    price: 149,
    rating: 4.8,
    reviews: 312,
    prepMinutes: 50,
    description:
        'Slow-cooked beef with prunes, almonds and sesame, simmered in a clay tagine.',
    image: 'assets/images/Moroccan/tagine_meat.jpg',
  ),
  Dish(
    name: 'Cheeseburger',
    category: 'American',
    price: 72.5,
    rating: 4.6,
    reviews: 428,
    prepMinutes: 20,
    description:
        'Grilled beef patty, melted cheddar, lettuce, tomato, pickles and house sauce.',
    image: 'assets/images/American/Cheeseburger.jpg',
  ),
  Dish(
    name: 'Sushi Platter',
    category: 'Asian',
    price: 199,
    rating: 4.9,
    reviews: 265,
    prepMinutes: 30,
    description:
        "Chef's selection of nigiri and maki with salmon, tuna and avocado.",
    image: 'assets/images/Asian/Sushi.jpg',
  ),
  Dish(
    name: 'Pasta Carbonara',
    category: 'Italian',
    price: 120,
    rating: 4.7,
    reviews: 341,
    prepMinutes: 25,
    description:
        'Spaghetti with crispy beef bacon, egg yolk, pecorino and black pepper.',
    image: 'assets/images/Italian/Pasta Carbonara.jpg',
  ),
  Dish(
    name: 'Classic Italian Lasagna',
    category: 'Italian',
    price: 109,
    rating: 4.5,
    reviews: 207,
    prepMinutes: 35,
    description:
        'Layers of fresh pasta, slow-cooked beef ragù, béchamel and parmesan.',
    image: 'assets/images/Italian/lazania.jpg',
  ),
  Dish(
    name: 'Pizza Margherita',
    category: 'Italian',
    price: 79,
    rating: 4.6,
    reviews: 389,
    prepMinutes: 20,
    description: 'Tomato sauce, fresh mozzarella and basil on a thin crust.',
    image: 'assets/images/Italian/pizzaa.jpg',
  ),
  Dish(
    name: 'Quattro Formaggi Pizza',
    category: 'Italian',
    price: 119,
    rating: 4.7,
    reviews: 176,
    prepMinutes: 22,
    description:
        'Mozzarella, gorgonzola, parmesan and fontina on a crispy crust.',
    image: 'assets/images/Italian/Quattro Formaggi Pizza.jpg',
  ),
  Dish(
    name: 'Cocktails',
    category: 'Drinks',
    price: 32,
    rating: 4.4,
    reviews: 154,
    prepMinutes: 8,
    description: 'Fresh fruit blends shaken with mint, lime and crushed ice.',
    image: 'assets/images/Drinks/cocktails.jpg',
  ),
  Dish(
    name: 'Oreo Chocolate Milkshake',
    category: 'Drinks',
    price: 27,
    rating: 4.8,
    reviews: 233,
    prepMinutes: 7,
    description:
        'Vanilla ice cream blended with Oreo cookies and chocolate sauce.',
    image: 'assets/images/Drinks/Oreo chocolate milkshakee.jpg',
  ),
  Dish(
    name: 'Coffee',
    category: 'Drinks',
    price: 25,
    rating: 4.5,
    reviews: 198,
    prepMinutes: 5,
    description: 'Freshly ground espresso, rich and smooth.',
    image: 'assets/images/Drinks/coffie.jpg',
  ),
  Dish(
    name: 'Tea',
    category: 'Drinks',
    price: 13,
    rating: 4.3,
    reviews: 287,
    prepMinutes: 5,
    description: 'Moroccan mint tea, poured the traditional way.',
    image: 'assets/images/Drinks/tea.jpg',
  ),
  Dish(
    name: 'Moroccan Harira',
    category: 'Moroccan',
    price: 29,
    rating: 4.7,
    reviews: 356,
    prepMinutes: 15,
    description:
        'Traditional tomato, lentil and chickpea soup with fresh herbs.',
    image: 'assets/images/Moroccan/harira.jpg',
  ),
  Dish(
    name: 'Royal Chicken Pastilla',
    category: 'Moroccan',
    price: 119,
    rating: 4.8,
    reviews: 219,
    prepMinutes: 40,
    description:
        'Flaky pastry filled with spiced chicken and almonds, dusted with cinnamon.',
    image: 'assets/images/Moroccan/pastilla.png',
  ),
  Dish(
    name: 'Traditional Moroccan Breakfast',
    category: 'Moroccan',
    price: 59,
    rating: 4.6,
    reviews: 164,
    prepMinutes: 20,
    description:
        'Msemen, baghrir, olive oil, honey, amlou, cheese and mint tea.',
    image: 'assets/images/Moroccan/moroccan breakfast.png',
  ),
  Dish(
    name: 'Crispy Fried Chicken',
    category: 'American',
    price: 89,
    rating: 4.5,
    reviews: 301,
    prepMinutes: 25,
    description:
        'Buttermilk-marinated chicken, fried until golden and crunchy.',
    image: 'assets/images/American/Crispy Fried Chicken.jpg',
  ),
  Dish(
    name: 'Classic American Hot Dog',
    category: 'American',
    price: 49,
    rating: 4.3,
    reviews: 142,
    prepMinutes: 12,
    description:
        'Grilled beef sausage in a soft bun with mustard, ketchup and onions.',
    image: 'assets/images/American/hotdog.jpg',
  ),
  Dish(
    name: 'Texas BBQ Ribs',
    category: 'American',
    price: 159,
    rating: 4.9,
    reviews: 278,
    prepMinutes: 45,
    description: 'Slow-smoked beef ribs glazed with a sticky, smoky BBQ sauce.',
    image: 'assets/images/American/Texas BBQ Ribs.jpg',
  ),
  Dish(
    name: 'Crispy Shrimp Tempura',
    category: 'Asian',
    price: 119,
    rating: 4.6,
    reviews: 189,
    prepMinutes: 20,
    description:
        'Shrimp in a light, crispy batter with sweet chili dipping sauce.',
    image: 'assets/images/Asian/Crispy Shrimp Tempura.jpg',
  ),
  Dish(
    name: 'Pan-Fried Dumplings',
    category: 'Asian',
    price: 89,
    rating: 4.5,
    reviews: 171,
    prepMinutes: 20,
    description:
        'Golden dumplings filled with chicken and vegetables, served with soy dip.',
    image: 'assets/images/Asian/idk.jpg',
  ),
  Dish(
    name: 'Japanese Chicken Ramen',
    category: 'Asian',
    price: 99,
    rating: 4.7,
    reviews: 244,
    prepMinutes: 25,
    description:
        'Rich chicken broth, noodles, soft-boiled egg, chicken and spring onions.',
    image: 'assets/images/Asian/Japanese Chicken Ramen.jpg',
  ),
];

/// 🎉 Special offers shown in the Home carousel.
const List<Promo> promos = [
  Promo(
    title: 'COUSCOUS ROYAL 🇲🇦',
    subtitle: 'Every Friday • Free Mint Tea!',
    image: 'assets/images/couscous.jpg',
  ),
  Promo(
    title: 'ITALIAN NIGHT 🇮🇹',
    subtitle: '25% OFF all Italian dishes tonight!',
    image: 'assets/images/pizza.jpg',
  ),
  Promo(
    title: 'MOROCCAN MORNING 🇲🇦',
    subtitle: 'Enjoy 20% OFF on all Moroccan breakfast dishes!',
    image: 'assets/images/Moroccan/moroccan breakfast.png',
  ),
];
