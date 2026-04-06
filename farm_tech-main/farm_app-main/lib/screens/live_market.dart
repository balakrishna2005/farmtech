import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class LiveMarketPricesPage extends StatefulWidget {
  const LiveMarketPricesPage({super.key});

  @override
  State<LiveMarketPricesPage> createState() => _LiveMarketPricesPageState();
}

class _LiveMarketPricesPageState extends State<LiveMarketPricesPage> {
  String _selectedRegion = 'All Regions';
  String _selectedCrop = 'All Crops';

  final List<String> _regions = [
    'All Regions',
    'Punjab',
    'Haryana',
    'Uttar Pradesh',
    'Maharashtra',
    'Karnataka',
    'Tamil Nadu',
    'Andhra Pradesh',
    'Telangana',
    'Gujarat',
    'Rajasthan',
  ];

  final List<String> _crops = [
    'All Crops',
    'Wheat',
    'Rice',
    'Maize',
    'Cotton',
    'Sugarcane',
    'Soybean',
    'Tomato',
    'Potato',
    'Onion',
    'Mustard',
  ];

  // Base prices for each crop (per quintal) - Fixed: Added missing Mustard
  final Map<String, int> _basePrices = {
    'Wheat': 2200,
    'Rice': 2800,
    'Maize': 1950,
    'Cotton': 6400,
    'Sugarcane': 350,
    'Soybean': 4200,
    'Tomato': 3000,
    'Potato': 1800,
    'Onion': 1400,
    'Mustard': 5500, // Fixed: Added missing Mustard price
  };

  // Regional price multipliers
  final Map<String, double> _regionalMultipliers = {
    'Punjab': 1.05,
    'Haryana': 1.02,
    'Uttar Pradesh': 0.98,
    'Maharashtra': 1.03,
    'Karnataka': 1.01,
    'Tamil Nadu': 1.04,
    'Andhra Pradesh': 0.99,
    'Telangana': 1.00,
    'Gujarat': 1.02,
    'Rajasthan': 0.97,
  };

  // Major markets for each region
  final Map<String, String> _regionalMarkets = {
    'Punjab': 'Ludhiana Mandi',
    'Haryana': 'Karnal Mandi',
    'Uttar Pradesh': 'Agra Mandi',
    'Maharashtra': 'Pune Mandi',
    'Karnataka': 'Bangalore Mandi',
    'Tamil Nadu': 'Chennai Mandi',
    'Andhra Pradesh': 'Vijayawada Mandi',
    'Telangana': 'Hyderabad Mandi',
    'Gujarat': 'Ahmedabad Mandi',
    'Rajasthan': 'Jaipur Mandi',
  };

  // Crop images with mixed extensions - Fixed: Added Mustard, removed Bajra
  final Map<String, String> _cropImages = {
    'Wheat': 'assets/images/crops/wheat.jpg',
    'Rice': 'assets/images/crops/rice.jpg',
    'Maize': 'assets/images/crops/maize.webp',
    'Cotton': 'assets/images/crops/cotton.webp',
    'Sugarcane': 'assets/images/crops/sugarcane.webp',
    'Soybean': 'assets/images/crops/soybean.webp',
    'Tomato': 'assets/images/crops/tomato.webp',
    'Potato': 'assets/images/crops/potato.jpg',
    'Onion': 'assets/images/crops/onion.jpeg',
    'Mustard': 'assets/images/crops/musterd.jpg', // Fixed: Added Mustard image
  };

  List<Map<String, dynamic>> get _marketPrices {
    final List<Map<String, dynamic>> prices = [];
    final Random random = Random();

    // Generate all 110 combinations (11 regions × 10 crops, excluding "All" options)
    for (int regionIndex = 1; regionIndex < _regions.length; regionIndex++) {
      for (int cropIndex = 1; cropIndex < _crops.length; cropIndex++) {
        final String region = _regions[regionIndex];
        final String crop = _crops[cropIndex];

        // Fixed: Added null safety check
        final int? basePrice = _basePrices[crop];
        final double? multiplier = _regionalMultipliers[region];
        final String? imagePath = _cropImages[crop];
        final String? market = _regionalMarkets[region];

        // Skip if any required data is missing
        if (basePrice == null ||
            multiplier == null ||
            imagePath == null ||
            market == null) {
          continue;
        }

        // Calculate price with regional multiplier and some randomness
        final double randomFactor =
            0.95 + (random.nextDouble() * 0.1); // ±5% randomness
        final int finalPrice = (basePrice * multiplier * randomFactor).round();

        // Generate random price change
        final double priceChange =
            -15 + (random.nextDouble() * 30); // -15% to +15%

        // Generate random last updated time
        final DateTime lastUpdated = DateTime.now().subtract(
          Duration(minutes: random.nextInt(180) + 10), // 10-190 minutes ago
        );

        prices.add({
          'crop': crop,
          'region': region,
          'price': finalPrice,
          'change': double.parse(priceChange.toStringAsFixed(1)),
          'market': market,
          'lastUpdated': lastUpdated,
          'image': imagePath,
        });
      }
    }

    return prices;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Market Prices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredPrices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildPriceCard(_filteredPrices[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedRegion,
                  decoration: InputDecoration(
                    labelText: 'Region',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _regions.map((region) {
                    return DropdownMenuItem(value: region, child: Text(region));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRegion = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedCrop,
                  decoration: InputDecoration(
                    labelText: 'Crop',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _crops.map((crop) {
                    return DropdownMenuItem(value: crop, child: Text(crop));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCrop = value!;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Prices are per quintal (100kg) and updated every 30 minutes',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(Map<String, dynamic> price) {
    final isPositive = price['change'] >= 0;
    final formattedDate = DateFormat('h:mm a').format(price['lastUpdated']);
    final formattedPrice = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
    ).format(price['price']);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: AssetImage(price['image']),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price['crop'],
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        formattedPrice,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${price['market']} • ${price['region']}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPositive
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPositive
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 16,
                              color: isPositive ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${price['change'].abs().toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: isPositive ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Updated $formattedDate',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.outline,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredPrices {
    return _marketPrices.where((price) {
      bool regionMatch =
          _selectedRegion == 'All Regions' ||
          price['region'] == _selectedRegion;
      bool cropMatch =
          _selectedCrop == 'All Crops' || price['crop'] == _selectedCrop;
      return regionMatch && cropMatch;
    }).toList();
  }
}
