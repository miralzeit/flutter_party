import '../../vendor/models/business.dart';
import '../models/marketplace_vendor.dart';

/// A single marketplace listing: the full vendor-panel [Business] (the same
/// model a vendor builds in the vendor app) plus the marketplace-card extras
/// (rating, photo, phone). This is the single source of truth shared by the
/// customer browse list and the vendor detail screen, so tapping a card shows
/// exactly the listing a vendor would publish.
class MarketplaceEntry {
  MarketplaceEntry({
    required this.business,
    required this.rating,
    required this.imageSeed,
    required this.phone,
  });

  final Business business;
  final double rating;
  final String imageSeed;
  final String phone;

  String get imageUrl => 'https://picsum.photos/seed/$imageSeed/640/420';
}

/// Customer-facing browse categories, aligned 1:1 with the [Business.category]
/// values used in [marketplaceCatalog].
const List<(String, String)> marketplaceCategories = [
  ('Halls', 'domain'),
  ('Catering', 'restaurant'),
  ('Photography', 'photo_camera'),
  ('Makeup', 'face'),
  ('Music', 'music_note'),
  ('Decor', 'local_florist'),
  ('Bakery', 'cake'),
  ('Planning', 'event_note'),
];

Business? marketplaceBusinessById(String id) {
  for (final entry in marketplaceCatalog) {
    if (entry.business.id == id) return entry.business;
  }
  return null;
}

/// Marketplace cards derived from the catalog, so the list and the detail
/// screen always agree.
List<MarketplaceVendor> marketplaceVendors(String currency) {
  return [
    for (final entry in marketplaceCatalog)
      MarketplaceVendor(
        id: entry.business.id,
        name: entry.business.name,
        description: entry.business.description,
        category: entry.business.category,
        priceLevel: '',
        priceAmount: entry.business.basePrice,
        priceCurrency: currency,
        rating: entry.rating,
        imageUrl: entry.imageUrl,
        phone: entry.phone,
        whatsapp: entry.business.whatsapp,
      ),
  ];
}

final List<MarketplaceEntry> marketplaceCatalog = [
  MarketplaceEntry(
    rating: 4.9,
    imageSeed: 'grandhall',
    phone: '+970591234567',
    business: Business(
      id: 'grandhall',
      name: 'The Grand Hall',
      category: 'Halls',
      description:
          'An elegant banquet hall in the heart of Bethlehem, purpose-built for weddings and large celebrations. Soaring ceilings, a grand chandelier and a landscaped outdoor garden make every event unforgettable.',
      basePrice: 4500,
      location: 'Bethlehem',
      address: 'Star Street 12, Bethlehem',
      businessHours: 'Sun–Fri, 10:00 AM – 11:00 PM',
      capacity: 500,
      whatsapp: '+970 59 123 4567',
      instagram: '@thegrandhall',
      facebook: 'facebook.com/thegrandhall',
      photoCount: 24,
      features: const [
        'Free Parking',
        'Air Conditioning',
        'Stage & Lighting',
        'Bridal Suite',
        'Outdoor Garden',
        'Wheelchair Access',
      ],
      services: [
        Service(
          name: 'Hall Rental — Evening',
          category: 'Standard',
          description: '6-hour evening booking including setup and cleanup.',
          price: 4500,
        ),
        Service(
          name: 'Hall Rental — Full Day',
          category: 'Premium',
          description: 'Exclusive full-day access with extended hours.',
          price: 7000,
        ),
        Service(
          name: 'Sound & Lighting',
          category: 'Add-on',
          description: 'Professional PA system and programmable stage lighting.',
          price: 900,
        ),
      ],
      packages: [
        Package(
          name: 'Silver Wedding Package',
          description: 'Evening hall rental with sound, lighting and coordination.',
          price: 5000,
          includedServices: [
            Service(name: 'Hall Rental — Evening', price: 4500),
            Service(name: 'Sound & Lighting', price: 900),
          ],
        ),
      ],
      faqs: [
        Faq(question: 'Is parking available?', answer: 'Yes — free on-site parking for up to 150 cars.'),
        Faq(question: 'Can we bring our own caterer?', answer: 'Absolutely. You may use our partner caterers or bring your own.'),
      ],
    ),
  ),
  MarketplaceEntry(
    rating: 4.7,
    imageSeed: 'rosegarden',
    phone: '+970592345678',
    business: Business(
      id: 'rosegarden',
      name: 'Rose Garden Venue',
      category: 'Halls',
      description: 'A romantic garden venue for intimate weddings and engagements, surrounded by roses and string lights.',
      basePrice: 3200,
      location: 'Beit Jala',
      address: 'Vine Road 4, Beit Jala',
      businessHours: 'Daily, 12:00 PM – 11:00 PM',
      capacity: 220,
      whatsapp: '+970 59 234 5678',
      photoCount: 15,
      features: const ['Outdoor Garden', 'String Lighting', 'Parking', 'Catering Kitchen'],
      services: [
        Service(name: 'Garden Rental — Evening', category: 'Standard', price: 3200),
        Service(name: 'Tent & Heating', category: 'Add-on', price: 700),
      ],
      packages: const [],
      faqs: [Faq(question: 'Is there a rain backup?', answer: 'Yes, a covered tent option is available.')],
    ),
  ),
  MarketplaceEntry(
    rating: 4.8,
    imageSeed: 'goldenfork',
    phone: '+970593456789',
    business: Business(
      id: 'goldenfork',
      name: 'Golden Fork Catering',
      category: 'Catering',
      description: 'Award-winning catering with regional and international menus, from plated dinners to grand buffets.',
      basePrice: 90,
      location: 'Bethlehem',
      address: 'Manger Street 30, Bethlehem',
      businessHours: 'Daily, 9:00 AM – 9:00 PM',
      whatsapp: '+970 59 345 6789',
      instagram: '@goldenfork',
      photoCount: 18,
      features: const ['Live Stations', 'Vegan Options', 'Waitstaff Included', 'Custom Menus'],
      services: [
        Service(name: 'Buffet Menu (per guest)', category: 'Standard', description: 'Choice of 3 mains, 5 sides and dessert.', price: 90),
        Service(name: 'Plated Dinner (per guest)', category: 'Premium', price: 140),
      ],
      packages: [
        Package(
          name: 'Wedding Feast (100 guests)',
          description: 'Buffet menu with live grill station and waitstaff.',
          price: 9500,
          includedServices: [Service(name: 'Buffet Menu x100', price: 9000), Service(name: 'Live Grill Station', price: 1200)],
        ),
      ],
      faqs: [Faq(question: 'Do you handle dietary restrictions?', answer: 'Yes — vegan, gluten-free and halal options are available.')],
    ),
  ),
  MarketplaceEntry(
    rating: 4.6,
    imageSeed: 'artisanbites',
    phone: '+970594567890',
    business: Business(
      id: 'artisanbites',
      name: 'Artisan Bites',
      category: 'Catering',
      description: 'Boutique catering specializing in gourmet canapés and dessert tables for smaller gatherings.',
      basePrice: 75,
      location: 'Beit Sahour',
      whatsapp: '+970 59 456 7890',
      photoCount: 11,
      features: const ['Canapés', 'Dessert Tables', 'Vegan Options'],
      services: [Service(name: 'Canapé Package (per guest)', category: 'Standard', price: 75)],
      packages: const [],
      faqs: const [],
    ),
  ),
  MarketplaceEntry(
    rating: 4.9,
    imageSeed: 'lumen',
    phone: '+970595678901',
    business: Business(
      id: 'lumen',
      name: 'Lumen Photography',
      category: 'Photography',
      description: 'Cinematic photo and video coverage that captures every moment of your big day.',
      basePrice: 1500,
      location: 'Bethlehem',
      businessHours: 'By appointment',
      whatsapp: '+970 59 567 8901',
      instagram: '@lumen.studio',
      photoCount: 30,
      features: const ['Photo + Video', 'Drone Coverage', 'Same-Day Teaser', 'Printed Album'],
      services: [
        Service(name: 'Full-Day Photography', category: 'Standard', description: '10 hours of coverage, edited gallery.', price: 1500),
        Service(name: 'Photo + Cinematic Video', category: 'Premium', price: 2600),
      ],
      packages: const [],
      faqs: [Faq(question: 'When do we receive our photos?', answer: 'A teaser within 48 hours and the full gallery within 3 weeks.')],
    ),
  ),
  MarketplaceEntry(
    rating: 4.5,
    imageSeed: 'goldenhour',
    phone: '+970596789012',
    business: Business(
      id: 'goldenhour',
      name: 'Golden Hour Studio',
      category: 'Photography',
      description: 'Natural-light portrait and event photography with a warm, timeless style.',
      basePrice: 1100,
      location: 'Beit Jala',
      whatsapp: '+970 59 678 9012',
      photoCount: 20,
      features: const ['Natural Light', 'Engagement Sessions', 'Printed Album'],
      services: [Service(name: 'Half-Day Coverage', category: 'Standard', price: 1100)],
      packages: const [],
      faqs: const [],
    ),
  ),
  MarketplaceEntry(
    rating: 4.6,
    imageSeed: 'glamstudio',
    phone: '+970597890123',
    business: Business(
      id: 'glamstudio',
      name: 'Glam Studio',
      category: 'Makeup',
      description: 'Bridal makeup and hair styling by certified artists, on-location or in-studio.',
      basePrice: 600,
      location: 'Bethlehem',
      businessHours: 'Sat–Thu, 9:00 AM – 8:00 PM',
      whatsapp: '+970 59 789 0123',
      instagram: '@glamstudio',
      photoCount: 16,
      features: const ['On-Location', 'Trial Session', 'Hair & Makeup', 'Party Groups'],
      services: [
        Service(name: 'Bridal Makeup & Hair', category: 'Premium', description: 'Includes a pre-wedding trial.', price: 600),
        Service(name: 'Guest Makeup', category: 'Standard', price: 180),
      ],
      packages: const [],
      faqs: [Faq(question: 'Do you travel to the venue?', answer: 'Yes, on-location styling is available across the Bethlehem area.')],
    ),
  ),
  MarketplaceEntry(
    rating: 4.5,
    imageSeed: 'nightbeat',
    phone: '+970598901234',
    business: Business(
      id: 'nightbeat',
      name: 'NightBeat Music',
      category: 'Music',
      description: 'Live band and DJ services with full sound and lighting for weddings and parties.',
      basePrice: 1200,
      location: 'Bethlehem',
      whatsapp: '+970 59 890 1234',
      photoCount: 12,
      features: const ['Live Band', 'DJ', 'Sound & Lighting', 'MC Services'],
      services: [
        Service(name: 'DJ + Sound System', category: 'Standard', price: 1200),
        Service(name: 'Live Band (4 pieces)', category: 'Premium', price: 2500),
      ],
      packages: const [],
      faqs: const [],
    ),
  ),
  MarketplaceEntry(
    rating: 4.8,
    imageSeed: 'bloomdecor',
    phone: '+970599012345',
    business: Business(
      id: 'bloomdecor',
      name: 'Bloom & Petal Decor',
      category: 'Decor',
      description: 'Floral design and full event styling — from ceremony arches to reception centerpieces.',
      basePrice: 1800,
      location: 'Beit Sahour',
      whatsapp: '+970 59 901 2345',
      instagram: '@bloomandpetal',
      photoCount: 22,
      features: const ['Fresh Flowers', 'Arches & Backdrops', 'Centerpieces', 'Lighting'],
      services: [
        Service(name: 'Full Venue Styling', category: 'Premium', description: 'Ceremony and reception decor.', price: 1800),
        Service(name: 'Ceremony Arch', category: 'Standard', price: 500),
      ],
      packages: const [],
      faqs: [Faq(question: 'Are flowers real or artificial?', answer: 'We use fresh seasonal flowers, with silk options on request.')],
    ),
  ),
  MarketplaceEntry(
    rating: 4.8,
    imageSeed: 'sweetlayers',
    phone: '+970590123456',
    business: Business(
      id: 'sweetlayers',
      name: 'Sweet Layers Bakery',
      category: 'Bakery',
      description: 'Custom wedding cakes and dessert tables made to order with premium ingredients.',
      basePrice: 450,
      location: 'Bethlehem',
      whatsapp: '+970 59 012 3456',
      instagram: '@sweetlayers',
      photoCount: 14,
      features: const ['Custom Designs', 'Tastings', 'Dessert Tables', 'Vegan Options'],
      services: [
        Service(name: 'Tiered Wedding Cake', category: 'Premium', description: 'Three-tier custom design, serves 100.', price: 450),
        Service(name: 'Dessert Table', category: 'Add-on', price: 350),
      ],
      packages: const [],
      faqs: const [],
    ),
  ),
  MarketplaceEntry(
    rating: 5.0,
    imageSeed: 'everafter',
    phone: '+970591112233',
    business: Business(
      id: 'everafter',
      name: 'Ever After Planners',
      category: 'Planning',
      description: 'End-to-end event planning and day-of coordination so you can enjoy your celebration stress-free.',
      basePrice: 3000,
      location: 'Bethlehem',
      businessHours: 'Sun–Fri, 9:00 AM – 6:00 PM',
      whatsapp: '+970 59 111 2233',
      instagram: '@everafter.plans',
      photoCount: 10,
      features: const ['Full Planning', 'Day-Of Coordination', 'Vendor Sourcing', 'Budget Management'],
      services: [
        Service(name: 'Full Wedding Planning', category: 'Premium', description: 'Planning from concept to execution.', price: 3000),
        Service(name: 'Day-Of Coordination', category: 'Standard', price: 900),
      ],
      packages: const [],
      faqs: [Faq(question: 'How early should we book?', answer: 'We recommend 6–9 months ahead for full planning.')],
    ),
  ),
];
