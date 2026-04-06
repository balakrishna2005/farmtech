import 'package:flutter/material.dart';

class CropRecommendationsPage extends StatefulWidget {
  const CropRecommendationsPage({super.key});

  @override
  State<CropRecommendationsPage> createState() =>
      _CropRecommendationsPageState();
}

class _CropRecommendationsPageState extends State<CropRecommendationsPage> {
  String selectedRegion = 'North India';
  String selectedSeason = 'Kharif';
  String selectedSoilType = 'Loamy';
  List<String> savedCrops = [];

  final List<String> regions = [
    'North India',
    'South India',
    'East India',
    'West India',
  ];
  final List<String> seasons = ['Kharif', 'Rabi', 'Zaid'];
  final List<String> soilTypes = ['Loamy', 'Clay', 'Sandy', 'Silt'];

  // Complete crop database with all combinations
  final List<Map<String, dynamic>> allCrops = [
    // North India - Kharif
    {
      'name': 'Rice',
      'regions': ['North India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 95,
      'duration': '120-150 days',
      'yield': '4-6 tons/hectare',
      'profit': '₹40,000-60,000/hectare',
      'waterReq': 'High',
      'temperature': '20-37°C',
      'rainfall': '100-200cm',
      'imageUrl': 'assets/images/crops/rice.jpg',
      'tips': [
        'Plant during monsoon season',
        'Ensure proper water management',
        'Use disease-resistant varieties',
      ],
      'details':
          'Rice is the staple food crop of India. It requires high temperature, high humidity and rainfall. It is mainly grown in plains of north India during monsoon season.',
    },
    {
      'name': 'Maize',
      'regions': ['North India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Loamy', 'Sandy'],
      'suitability': 85,
      'duration': '90-120 days',
      'yield': '5-7 tons/hectare',
      'profit': '₹45,000-65,000/hectare',
      'waterReq': 'Medium',
      'temperature': '21-27°C',
      'rainfall': '60-120cm',
      'imageUrl': 'assets/images/crops/maize.webp',
      'tips': [
        'Choose hybrid varieties',
        'Maintain proper spacing',
        'Apply nitrogen fertilizer',
      ],
      'details':
          'Maize is an important cereal crop. It can be grown in various soil types and climatic conditions. It is used for human consumption, animal feed, and industrial purposes.',
    },
    {
      'name': 'Cotton',
      'regions': ['North India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 82,
      'duration': '180-200 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹80,000-120,000/hectare',
      'waterReq': 'High',
      'temperature': '21-30°C',
      'rainfall': '50-100cm',
      'imageUrl': 'assets/images/crops/cotton.webp',
      'tips': [
        'Use certified seeds',
        'Monitor for pests regularly',
        'Ensure good drainage',
      ],
      'details':
          'Cotton is the most important fiber crop of India. It requires a long frost-free period, plenty of sunshine and moderate rainfall.',
    },
    {
      'name': 'Sugarcane',
      'regions': ['North India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 88,
      'duration': '300-365 days',
      'yield': '70-90 tons/hectare',
      'profit': '₹120,000-180,000/hectare',
      'waterReq': 'Very High',
      'temperature': '20-30°C',
      'rainfall': '75-150cm',
      'imageUrl': 'assets/images/crops/sugarcane.webp',
      'tips': [
        'Plant in well-drained soil',
        'Ensure continuous water supply',
        'Apply organic manure',
      ],
      'details':
          'Sugarcane is a tropical crop that requires hot and humid climate. It is the main source of sugar in India.',
    },

    // North India - Rabi
    {
      'name': 'Wheat',
      'regions': ['North India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Loamy', 'Clay'],
      'suitability': 95,
      'duration': '110-130 days',
      'yield': '3-4 tons/hectare',
      'profit': '₹35,000-50,000/hectare',
      'waterReq': 'Medium',
      'temperature': '15-25°C',
      'rainfall': '75-100cm',
      'imageUrl': 'assets/images/crops/wheat.jpg',
      'tips': [
        'Sow in November-December',
        'Apply balanced fertilizers',
        'Control weeds early',
      ],
      'details':
          'Wheat is the second most important cereal crop of India. It is grown in winter season and requires cool climate during growing period.',
    },
    {
      'name': 'Barley',
      'regions': ['North India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Loamy', 'Sandy', 'Clay'],
      'suitability': 80,
      'duration': '90-120 days',
      'yield': '2.5-3.5 tons/hectare',
      'profit': '₹25,000-40,000/hectare',
      'waterReq': 'Low',
      'temperature': '12-20°C',
      'rainfall': '50-100cm',
      'imageUrl': 'assets/images/crops/barley.jpg',
      'tips': [
        'Tolerates saline soil',
        'Early sowing recommended',
        'Requires less water than wheat',
      ],
      'details':
          'Barley is a hardy crop that can tolerate drought and salinity better than wheat. It is used for animal feed and brewing.',
    },
    {
      'name': 'Mustard',
      'regions': ['North India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Loamy', 'Sandy'],
      'suitability': 82,
      'duration': '90-120 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹45,000-70,000/hectare',
      'waterReq': 'Low',
      'temperature': '10-25°C',
      'rainfall': '25-40cm',
      'imageUrl': 'assets/images/crops/musterd.jpg',
      'tips': [
        'Sow in October-November',
        'Apply phosphorus fertilizer',
        'Harvest when pods turn brown',
      ],
      'details':
          'Mustard is an important oilseed crop grown during winter season. It is drought tolerant and can grow in marginal lands.',
    },
    {
      'name': 'Gram (Chickpea)',
      'regions': ['North India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 85,
      'duration': '90-120 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹40,000-60,000/hectare',
      'waterReq': 'Low',
      'temperature': '15-25°C',
      'rainfall': '30-40cm',
      'imageUrl': 'assets/images/crops/chickpea.png',
      'tips': [
        'Sow in November',
        'Avoid waterlogging',
        'Good for crop rotation',
      ],
      'details':
          'Gram is the most important pulse crop of India. It is a legume that fixes nitrogen in soil, making it excellent for crop rotation.',
    },

    // North India - Zaid
    {
      'name': 'Watermelon',
      'regions': ['North India'],
      'seasons': ['Zaid'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 78,
      'duration': '80-100 days',
      'yield': '20-30 tons/hectare',
      'profit': '₹60,000-90,000/hectare',
      'waterReq': 'High',
      'temperature': '25-35°C',
      'rainfall': '50-75cm',
      'imageUrl': 'assets/images/crops/watermelon.webp',
      'tips': [
        'Plant in March-April',
        'Ensure good drainage',
        'Protect from strong winds',
      ],
      'details':
          'Watermelon is a summer crop that requires hot climate and abundant sunshine. It is grown for its juicy fruit.',
    },
    {
      'name': 'Fodder Maize',
      'regions': ['North India'],
      'seasons': ['Zaid'],
      'soilTypes': ['Loamy', 'Clay'],
      'suitability': 80,
      'duration': '60-80 days',
      'yield': '40-50 tons/hectare',
      'profit': '₹25,000-35,000/hectare',
      'waterReq': 'High',
      'temperature': '20-30°C',
      'rainfall': '75-100cm',
      'imageUrl': 'assets/images/crops/fodder_maize.jpg',
      'tips': [
        'Sow in March-April',
        'Harvest at milk stage',
        'Provides excellent cattle feed',
      ],
      'details':
          'Fodder maize is grown specifically for animal feed. It provides nutritious green fodder for livestock.',
    },

    // South India - Kharif
    {
      'name': 'Rice',
      'regions': ['South India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 92,
      'duration': '120-150 days',
      'yield': '4-6 tons/hectare',
      'profit': '₹38,000-58,000/hectare',
      'waterReq': 'High',
      'temperature': '20-35°C',
      'rainfall': '100-200cm',
      'imageUrl': 'assets/images/crops/rice.jpg',
      'tips': [
        'Traditional rice growing region',
        'Use local varieties',
        'Proper water management essential',
      ],
      'details':
          'South India is the major rice producing region. The coastal areas and river deltas are ideal for rice cultivation.',
    },
    {
      'name': 'Ragi (Finger Millet)',
      'regions': ['South India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 88,
      'duration': '90-120 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹35,000-50,000/hectare',
      'waterReq': 'Low',
      'temperature': '20-30°C',
      'rainfall': '50-100cm',
      'imageUrl': 'assets/images/crops/ragi.webp',
      'tips': [
        'Drought tolerant crop',
        'Good for marginal lands',
        'Rich in nutrients',
      ],
      'details':
          'Ragi is a nutritious millet crop that can withstand drought conditions. It is a staple food in South India.',
    },
    {
      'name': 'Groundnut',
      'regions': ['South India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 90,
      'duration': '90-120 days',
      'yield': '2-3 tons/hectare',
      'profit': '₹50,000-80,000/hectare',
      'waterReq': 'Medium',
      'temperature': '20-30°C',
      'rainfall': '50-125cm',
      'imageUrl': 'assets/images/crops/groundnut.webp',
      'tips': [
        'Requires well-drained soil',
        'Apply gypsum for better pod formation',
        'Harvest at proper maturity',
      ],
      'details':
          'Groundnut is an important oilseed crop of South India. It is also known as peanut and is rich in protein and oil.',
    },
    {
      'name': 'Jowar (Sorghum)',
      'regions': ['South India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy', 'Clay'],
      'suitability': 85,
      'duration': '90-120 days',
      'yield': '2-3 tons/hectare',
      'profit': '₹30,000-45,000/hectare',
      'waterReq': 'Low',
      'temperature': '20-32°C',
      'rainfall': '40-100cm',
      'imageUrl': 'assets/images/crops/jowar.jpg',
      'tips': [
        'Drought tolerant',
        'Can grow in poor soils',
        'Good for dry regions',
      ],
      'details':
          'Jowar is a drought-resistant crop that can grow in areas with low rainfall. It is used for food and fodder.',
    },

    // South India - Rabi
    {
      'name': 'Rice',
      'regions': ['South India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 88,
      'duration': '120-150 days',
      'yield': '3.5-5 tons/hectare',
      'profit': '₹35,000-55,000/hectare',
      'waterReq': 'High',
      'temperature': '18-32°C',
      'rainfall': '100-150cm',
      'imageUrl': 'assets/images/crops/rice.jpg',
      'tips': [
        'Second rice crop of the year',
        'Requires irrigation',
        'Use short duration varieties',
      ],
      'details':
          'Rabi rice is the second crop grown in South India with the help of irrigation from rivers and tanks.',
    },
    {
      'name': 'Sunflower',
      'regions': ['South India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 85,
      'duration': '90-120 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹45,000-65,000/hectare',
      'waterReq': 'Medium',
      'temperature': '15-25°C',
      'rainfall': '50-80cm',
      'imageUrl': 'assets/images/crops/sunflower.jpg',
      'tips': [
        'Plant in November-December',
        'Requires good sunshine',
        'Apply potash fertilizer',
      ],
      'details':
          'Sunflower is an important oilseed crop grown during winter season. It produces high quality edible oil.',
    },
    {
      'name': 'Safflower',
      'regions': ['South India'],
      'seasons': ['Rabi'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 82,
      'duration': '120-150 days',
      'yield': '1-1.5 tons/hectare',
      'profit': '₹40,000-60,000/hectare',
      'waterReq': 'Low',
      'temperature': '15-25°C',
      'rainfall': '40-60cm',
      'imageUrl': 'assets/images/crops/safflower.jpg',
      'tips': [
        'Drought tolerant',
        'Deep tap root system',
        'Good for dry farming',
      ],
      'details':
          'Safflower is a drought-resistant oilseed crop that can grow in areas with limited water availability.',
    },

    // Continue with East India and West India crops...
    // East India - Kharif
    {
      'name': 'Rice',
      'regions': ['East India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 98,
      'duration': '120-150 days',
      'yield': '4.5-6.5 tons/hectare',
      'profit': '₹42,000-62,000/hectare',
      'waterReq': 'High',
      'temperature': '20-35°C',
      'rainfall': '120-250cm',
      'imageUrl': 'assets/images/crops/rice.jpg',
      'tips': [
        'Abundant rainfall region',
        'Multiple rice crops possible',
        'Traditional rice bowl of India',
      ],
      'details':
          'East India, especially West Bengal, is known as the rice bowl of India due to abundant rainfall and fertile soil.',
    },
    {
      'name': 'Jute',
      'regions': ['East India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 95,
      'duration': '120-150 days',
      'yield': '2.5-3.5 tons/hectare',
      'profit': '₹60,000-90,000/hectare',
      'waterReq': 'Very High',
      'temperature': '20-35°C',
      'rainfall': '120-200cm',
      'imageUrl': 'assets/images/crops/jute.jpg',
      'tips': [
        'Requires high humidity',
        'Retting process important',
        'Export potential high',
      ],
      'details':
          'Jute is the golden fiber of India, primarily grown in West Bengal and Assam. It requires high temperature and humidity.',
    },
    {
      'name': 'Tea',
      'regions': ['East India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 92,
      'duration': 'Perennial',
      'yield': '2-3 tons/hectare',
      'profit': '₹200,000-300,000/hectare',
      'waterReq': 'High',
      'temperature': '15-30°C',
      'rainfall': '150-300cm',
      'imageUrl': 'assets/images/crops/tea.avif',
      'tips': [
        'Requires high altitude',
        'Well-drained soil essential',
        'Regular pruning needed',
      ],
      'details':
          'Tea is a plantation crop grown in hilly areas of East India. Darjeeling tea is world famous.',
    },

    // West India - Kharif
    {
      'name': 'Cotton',
      'regions': ['West India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 95,
      'duration': '180-200 days',
      'yield': '2-3 tons/hectare',
      'profit': '₹100,000-150,000/hectare',
      'waterReq': 'High',
      'temperature': '21-30°C',
      'rainfall': '50-100cm',
      'imageUrl': 'assets/images/crops/cotton.webp',
      'tips': [
        'Major cotton producing region',
        'Use Bt cotton varieties',
        'Pest management crucial',
      ],
      'details':
          'West India, particularly Gujarat and Maharashtra, is the largest cotton producing region in India.',
    },
    {
      'name': 'Sugarcane',
      'regions': ['West India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Clay', 'Loamy'],
      'suitability': 90,
      'duration': '300-365 days',
      'yield': '80-100 tons/hectare',
      'profit': '₹140,000-200,000/hectare',
      'waterReq': 'Very High',
      'temperature': '20-30°C',
      'rainfall': '75-150cm',
      'imageUrl': 'assets/images/crops/sugarcane.webp',
      'tips': [
        'High sugar content varieties',
        'Drip irrigation recommended',
        'Mechanization possible',
      ],
      'details':
          'Maharashtra is the largest sugarcane producing state with high sugar recovery percentage.',
    },
    {
      'name': 'Bajra (Pearl Millet)',
      'regions': ['West India'],
      'seasons': ['Kharif'],
      'soilTypes': ['Sandy', 'Loamy'],
      'suitability': 88,
      'duration': '70-90 days',
      'yield': '1.5-2.5 tons/hectare',
      'profit': '₹30,000-45,000/hectare',
      'waterReq': 'Low',
      'temperature': '20-35°C',
      'rainfall': '40-80cm',
      'imageUrl': 'assets/images/crops/bajra.png',
      'tips': ['Drought tolerant', 'Heat resistant', 'Good for arid regions'],
      'details':
          'Bajra is well adapted to hot and dry climate of western India. It is nutritious and drought tolerant.',
    },

    // Add more crops for other combinations...
    // This is a sample, you can expand with more crops for each region-season-soil combination
  ];

  List<Map<String, dynamic>> get filteredCrops {
    return allCrops.where((crop) {
      return crop['regions'].contains(selectedRegion) &&
          crop['seasons'].contains(selectedSeason) &&
          crop['soilTypes'].contains(selectedSoilType);
    }).toList()..sort((a, b) => b['suitability'].compareTo(a['suitability']));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Crop Recommendations',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.bookmark, color: Colors.black87),
                if (savedCrops.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${savedCrops.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => _showSavedCrops(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildFilters(),
          _buildResultsHeader(),
          Expanded(child: _buildRecommendations()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI-Powered Crop Suggestions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Get personalized crop recommendations based on your conditions',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.eco, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildDropdown('Region', selectedRegion, regions, (
                  value,
                ) {
                  setState(() {
                    selectedRegion = value!;
                  });
                }),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown('Season', selectedSeason, seasons, (
                  value,
                ) {
                  setState(() {
                    selectedSeason = value!;
                  });
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDropdown('Soil Type', selectedSoilType, soilTypes, (value) {
            setState(() {
              selectedSoilType = value!;
            });
          }),
        ],
      ),
    );
  }

  Widget _buildResultsHeader() {
    final filteredList = filteredCrops;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            'Found ${filteredList.length} suitable crops',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          if (filteredList.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Best Match: ${filteredList.first['suitability']}%',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: Container(),
            onChanged: onChanged,
            items: items.map((item) {
              return DropdownMenuItem<String>(value: item, child: Text(item));
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations() {
    final filteredList = filteredCrops;

    if (filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No crops found for selected criteria',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final crop = filteredList[index];
        return _buildCropCard(crop);
      },
    );
  }

  Widget _buildCropCard(Map<String, dynamic> crop) {
    final bool isSaved = savedCrops.contains(crop['name']);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(crop['imageUrl']),
                      fit: BoxFit.cover,
                      onError: (error, stackTrace) {
                        // Fallback to gradient if image fails to load
                      },
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getSuitabilityColor(crop['suitability']),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${crop['suitability']}% Match',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: IconButton(
                  onPressed: () => _toggleSaveCrop(crop['name']),
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? Colors.purple : Colors.white,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: isSaved ? Colors.white : Colors.black26,
                    shape: const CircleBorder(),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      crop['name'],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        crop['seasons'].join(', '),
                        style: TextStyle(
                          color: Colors.purple.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Duration',
                        crop['duration'],
                        Icons.schedule,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        'Yield',
                        crop['yield'],
                        Icons.agriculture,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Profit',
                        crop['profit'],
                        Icons.monetization_on,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoItem(
                        'Water',
                        crop['waterReq'],
                        Icons.water_drop,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Growing Tips',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                ...crop['tips']
                    .map<Widget>(
                      (tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tip,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showCropDetails(crop),
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: const Text('More Details'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _toggleSaveCrop(crop['name']),
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_add,
                          size: 18,
                        ),
                        label: Text(isSaved ? 'Saved' : 'Save Crop'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSaved ? Colors.grey : Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getSuitabilityColor(int suitability) {
    if (suitability >= 90) return Colors.green;
    if (suitability >= 80) return Colors.orange;
    return Colors.red;
  }

  void _toggleSaveCrop(String cropName) {
    setState(() {
      if (savedCrops.contains(cropName)) {
        savedCrops.remove(cropName);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$cropName removed from saved crops'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        savedCrops.add(cropName);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$cropName saved to watchlist'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _showCropDetails(Map<String, dynamic> crop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  width: 40,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  alignment: Alignment.center,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(crop['imageUrl']),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            crop['name'],
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getSuitabilityColor(crop['suitability']),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${crop['suitability']}% Match',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        crop['details'],
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Crop Information',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow('Season', crop['seasons'].join(', ')),
                      _buildDetailRow(
                        'Suitable Soil',
                        crop['soilTypes'].join(', '),
                      ),
                      _buildDetailRow('Duration', crop['duration']),
                      _buildDetailRow('Expected Yield', crop['yield']),
                      _buildDetailRow('Profit Potential', crop['profit']),
                      _buildDetailRow('Water Requirement', crop['waterReq']),
                      _buildDetailRow('Temperature', crop['temperature']),
                      _buildDetailRow('Rainfall', crop['rainfall']),
                      const SizedBox(height: 24),
                      const Text(
                        'Growing Tips',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...crop['tips'].map<Widget>(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                size: 20,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade700,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _toggleSaveCrop(crop['name']),
                          icon: Icon(
                            savedCrops.contains(crop['name'])
                                ? Icons.bookmark
                                : Icons.bookmark_add,
                            size: 20,
                          ),
                          label: Text(
                            savedCrops.contains(crop['name'])
                                ? 'Remove from Saved'
                                : 'Save to Watchlist',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: savedCrops.contains(crop['name'])
                                ? Colors.red
                                : Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedCrops() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 4,
              width: 40,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Saved Crops',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            if (savedCrops.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No saved crops yet',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            else
              ...savedCrops.map(
                (cropName) => ListTile(
                  leading: const Icon(Icons.bookmark, color: Colors.purple),
                  title: Text(cropName),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => _toggleSaveCrop(cropName),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
