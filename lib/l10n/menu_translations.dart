import 'package:gourmet_elite/l10n/language_controller.dart';

/// 🍽️ Translations of the menu (dish names, descriptions, categories,
/// sizes, extras, promos).
///
/// The menu data stays in English everywhere in the code (cart, favorites,
/// saved orders use those names), and is translated only when shown:
///   Text(trMenu(dish.name))
String trMenu(String english) {
  final String lang = LanguageController.locale.value.languageCode;
  if (lang == 'en') return english;
  final entry = _menu[english];
  if (entry == null) return english;
  return lang == 'fr' ? entry.$1 : entry.$2;
}

// English => (Français, العربية)
const Map<String, (String, String)> _menu = {
  // ── categories ──
  'Italian': ('Italienne', 'إيطالي'),
  'Moroccan': ('Marocaine', 'مغربي'),
  'American': ('Américaine', 'أمريكي'),
  'Asian': ('Asiatique', 'آسيوي'),
  'Drinks': ('Boissons', 'مشروبات'),

  // ── dishes ──
  'Tagine Meat': ('Tajine à la viande', 'طاجين باللحم'),
  'Slow-cooked beef with prunes, almonds and sesame, simmered in a clay tagine.': (
    'Bœuf mijoté aux pruneaux, amandes et sésame, cuit lentement dans un tajine en terre.',
    'لحم بقري مطهو ببطء مع البرقوق واللوز والسمسم في طاجين فخاري.',
  ),
  'Cheeseburger': ('Cheeseburger', 'تشيز برغر'),
  'Grilled beef patty, melted cheddar, lettuce, tomato, pickles and house sauce.': (
    'Steak de bœuf grillé, cheddar fondu, salade, tomate, cornichons et sauce maison.',
    'قطعة لحم بقري مشوية مع جبن شيدر ذائب وخس وطماطم ومخلل وصلصة البيت.',
  ),
  'Sushi Platter': ('Plateau de sushis', 'طبق سوشي'),
  "Chef's selection of nigiri and maki with salmon, tuna and avocado.": (
    'Sélection du chef de nigiris et makis au saumon, thon et avocat.',
    'تشكيلة الشيف من النيجيري والماكي بالسلمون والتونة والأفوكادو.',
  ),
  'Pasta Carbonara': ('Pâtes carbonara', 'باستا كاربونارا'),
  'Spaghetti with crispy beef bacon, egg yolk, pecorino and black pepper.': (
    'Spaghetti au bacon de bœuf croustillant, jaune d\'œuf, pecorino et poivre noir.',
    'سباغيتي مع لحم بقري مقدد مقرمش وصفار البيض وجبن البيكورينو والفلفل الأسود.',
  ),
  'Classic Italian Lasagna': ('Lasagnes italiennes', 'لازانيا إيطالية'),
  'Layers of fresh pasta, slow-cooked beef ragù, béchamel and parmesan.': (
    'Couches de pâtes fraîches, ragù de bœuf mijoté, béchamel et parmesan.',
    'طبقات من المعكرونة الطازجة مع صلصة اللحم والبشاميل والبارميزان.',
  ),
  'Pizza Margherita': ('Pizza Margherita', 'بيتزا مارغريتا'),
  'Tomato sauce, fresh mozzarella and basil on a thin crust.': (
    'Sauce tomate, mozzarella fraîche et basilic sur pâte fine.',
    'صلصة طماطم وموزاريلا طازجة وريحان على عجينة رقيقة.',
  ),
  'Quattro Formaggi Pizza': ('Pizza Quatre Fromages', 'بيتزا الأجبان الأربعة'),
  'Mozzarella, gorgonzola, parmesan and fontina on a crispy crust.': (
    'Mozzarella, gorgonzola, parmesan et fontina sur pâte croustillante.',
    'موزاريلا وغورغونزولا وبارميزان وفونتينا على عجينة مقرمشة.',
  ),
  'Cocktails': ('Cocktails', 'كوكتيلات'),
  'Fresh fruit blends shaken with mint, lime and crushed ice.': (
    'Mélanges de fruits frais avec menthe, citron vert et glace pilée.',
    'مزيج من الفواكه الطازجة مع النعناع والليمون والثلج المجروش.',
  ),
  'Oreo Chocolate Milkshake': (
    'Milkshake Oreo chocolat',
    'ميلك شيك أوريو بالشوكولاتة',
  ),
  'Vanilla ice cream blended with Oreo cookies and chocolate sauce.': (
    'Glace vanille mixée avec des biscuits Oreo et sauce chocolat.',
    'آيس كريم بالفانيليا مخلوط مع بسكويت أوريو وصلصة الشوكولاتة.',
  ),
  'Coffee': ('Café', 'قهوة'),
  'Freshly ground espresso, rich and smooth.': (
    'Espresso fraîchement moulu, riche et onctueux.',
    'إسبريسو مطحون طازجًا، غني وناعم.',
  ),
  'Tea': ('Thé', 'شاي'),
  'Moroccan mint tea, poured the traditional way.': (
    'Thé marocain à la menthe, servi de façon traditionnelle.',
    'شاي مغربي بالنعناع يُسكب بالطريقة التقليدية.',
  ),
  'Moroccan Harira': ('Harira marocaine', 'حريرة مغربية'),
  'Traditional tomato, lentil and chickpea soup with fresh herbs.': (
    'Soupe traditionnelle à la tomate, lentilles et pois chiches aux herbes fraîches.',
    'حساء تقليدي بالطماطم والعدس والحمص مع الأعشاب الطازجة.',
  ),
  'Royal Chicken Pastilla': (
    'Pastilla royale au poulet',
    'بسطيلة الدجاج الملكية',
  ),
  'Flaky pastry filled with spiced chicken and almonds, dusted with cinnamon.':
      (
        'Feuilleté garni de poulet épicé et d\'amandes, saupoudré de cannelle.',
        'عجينة مورقة محشوة بالدجاج المتبل واللوز ومرشوشة بالقرفة.',
      ),
  'Traditional Moroccan Breakfast': (
    'Petit-déjeuner marocain',
    'فطور مغربي تقليدي',
  ),
  'Msemen, baghrir, olive oil, honey, amlou, cheese and mint tea.': (
    'Msemen, baghrir, huile d\'olive, miel, amlou, fromage et thé à la menthe.',
    'مسمن وبغرير وزيت زيتون وعسل وأملو وجبن وشاي بالنعناع.',
  ),
  'Crispy Fried Chicken': ('Poulet frit croustillant', 'دجاج مقلي مقرمش'),
  'Buttermilk-marinated chicken, fried until golden and crunchy.': (
    'Poulet mariné au babeurre, frit jusqu\'à ce qu\'il soit doré et croustillant.',
    'دجاج متبل باللبن ومقلي حتى يصبح ذهبيًا ومقرمشًا.',
  ),
  'Classic American Hot Dog': ('Hot-dog américain', 'هوت دوغ أمريكي'),
  'Grilled beef sausage in a soft bun with mustard, ketchup and onions.': (
    'Saucisse de bœuf grillée dans un pain moelleux, moutarde, ketchup et oignons.',
    'نقانق لحم بقري مشوية في خبز طري مع الخردل والكاتشب والبصل.',
  ),
  'Texas BBQ Ribs': ('Travers BBQ du Texas', 'ضلوع باربيكيو تكساس'),
  'Slow-smoked beef ribs glazed with a sticky, smoky BBQ sauce.': (
    'Travers de bœuf fumés lentement, nappés d\'une sauce BBQ fumée.',
    'ضلوع لحم بقري مدخنة ببطء ومغطاة بصلصة باربيكيو مدخنة.',
  ),
  'Crispy Shrimp Tempura': ('Tempura de crevettes', 'تمبورا الروبيان المقرمشة'),
  'Shrimp in a light, crispy batter with sweet chili dipping sauce.': (
    'Crevettes en pâte légère et croustillante, sauce chili douce.',
    'روبيان بعجينة خفيفة ومقرمشة مع صلصة الفلفل الحلو.',
  ),
  'Pan-Fried Dumplings': ('Raviolis poêlés', 'زلابية مقلية'),
  'Golden dumplings filled with chicken and vegetables, served with soy dip.': (
    'Raviolis dorés au poulet et légumes, servis avec sauce soja.',
    'زلابية ذهبية محشوة بالدجاج والخضار تقدم مع صلصة الصويا.',
  ),
  'Japanese Chicken Ramen': ('Ramen japonais au poulet', 'رامن ياباني بالدجاج'),
  'Rich chicken broth, noodles, soft-boiled egg, chicken and spring onions.': (
    'Bouillon de poulet riche, nouilles, œuf mollet, poulet et oignons verts.',
    'مرق دجاج غني مع نودلز وبيض مسلوق ودجاج وبصل أخضر.',
  ),

  // ── sizes ──
  'Regular': ('Normale', 'عادي'),
  'Small': ('Petite', 'صغير'),
  'Medium': ('Moyenne', 'متوسط'),
  'Large': ('Grande', 'كبير'),

  // ── extras ──
  'Extra cheese': ('Supplément fromage', 'جبن إضافي'),
  'Mushrooms': ('Champignons', 'فطر'),
  'Olives': ('Olives', 'زيتون'),
  'Spicy oil': ('Huile pimentée', 'زيت حار'),
  'Extra bread': ('Pain supplémentaire', 'خبز إضافي'),
  'Extra olives': ('Olives en plus', 'زيتون إضافي'),
  'Preserved lemon': ('Citron confit', 'حامض مصبّر'),
  'Harissa': ('Harissa', 'هريسة'),
  'Bacon': ('Bacon', 'لحم مقدد'),
  'Side of fries': ('Portion de frites', 'بطاطس مقلية'),
  'Extra sauce': ('Sauce en plus', 'صلصة إضافية'),
  'Extra wasabi': ('Wasabi en plus', 'واسابي إضافي'),
  'Extra ginger': ('Gingembre en plus', 'زنجبيل إضافي'),
  'Spicy mayo': ('Mayo épicée', 'مايونيز حار'),
  'Extra soy sauce': ('Sauce soja en plus', 'صلصة صويا إضافية'),
  'Extra ice': ('Glaçons en plus', 'ثلج إضافي'),
  'Whipped cream': ('Crème fouettée', 'كريمة مخفوقة'),
  'Extra shot': ('Shot en plus', 'جرعة إضافية'),
  'Sugar-free': ('Sans sucre', 'بدون سكر'),

  // ── promos ──
  'COUSCOUS ROYAL 🇲🇦': ('COUSCOUS ROYAL 🇲🇦', 'الكسكس الملكي 🇲🇦'),
  'Every Friday • Free Mint Tea!': (
    'Chaque vendredi • Thé à la menthe offert !',
    'كل جمعة • شاي بالنعناع مجانًا!',
  ),
  'ITALIAN NIGHT 🇮🇹': ('SOIRÉE ITALIENNE 🇮🇹', 'ليلة إيطالية 🇮🇹'),
  '25% OFF all Italian dishes tonight!': (
    '-25 % sur tous les plats italiens ce soir !',
    'خصم 25% على كل الأطباق الإيطالية الليلة!',
  ),
  'MOROCCAN MORNING 🇲🇦': ('MATIN MAROCAIN 🇲🇦', 'صباح مغربي 🇲🇦'),
  'Enjoy 20% OFF on all Moroccan breakfast dishes!': (
    '-20 % sur tous les petits-déjeuners marocains !',
    'خصم 20% على كل أطباق الفطور المغربي!',
  ),
};
