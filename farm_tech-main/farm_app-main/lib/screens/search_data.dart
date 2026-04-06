class SearchItem {
  final String title;
  final String category; // e.g. "Agriculture", "Market Prices"
  final String description;
  final String route; // which page to open

  SearchItem({
    required this.title,
    required this.category,
    required this.description,
    required this.route,
  });
}

// Dummy data (replace with Firestore fetching later)
List<SearchItem> farmTechData = [
  SearchItem(
    title: 'Organic Fertilizer Techniques',
    category: 'Modern Agriculture',
    description: 'Improve soil fertility with eco-friendly fertilizers.',
    route: '/modern-agriculture',
  ),
  SearchItem(
    title: 'Paddy Crop Market Price',
    category: 'Market Prices',
    description: 'Current market prices for paddy crops.',
    route: '/market-prices',
  ),
  SearchItem(
    title: 'Government Subsidy for Drip Irrigation',
    category: 'Government Schemes',
    description: '50% subsidy available for drip irrigation systems.',
    route: '/gov-schemes',
  ),
];
