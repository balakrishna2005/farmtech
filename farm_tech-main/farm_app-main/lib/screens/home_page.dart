import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farm_app/screens/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late Timer _priceTimer;
  late Timer _weatherTimer;
  int _currentCropIndex = 0;
  late AnimationController _priceAnimationController;
  late AnimationController _searchAnimationController;
  late Animation<double> _priceAnimation;
  late Animation<double> _searchAnimation;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // User data
  User? currentUser;
  Map<String, dynamic>? userData;
  String userDisplayName = 'Farmer';

  // Weather data
  Map<String, dynamic> _weatherData = {
    'temperature': '28',
    'condition': 'Sunny',
    'icon': Icons.wb_sunny,
    'humidity': '65',
    'windSpeed': '12',
    'feelsLike': '32',
    'uvIndex': '7',
    'pressure': '1013',
    'visibility': '10',
  };
  bool _isLoadingWeather = false;

  // Search suggestions
  List<String> _searchSuggestions = [];
  List<String> _allSearchItems = [
    'Wheat farming techniques',
    'Rice cultivation methods',
    'Organic farming practices',
    'Pest control solutions',
    'Soil testing procedures',
    'Irrigation systems',
    'Fertilizer recommendations',
    'Crop rotation benefits',
    'Weather forecasting',
    'Market price analysis',
    'Government farming schemes',
    'Seed varieties comparison',
    'Harvesting equipment',
    'Storage solutions',
    'Agricultural loans',
  ];

  final List<Map<String, String>> _crops = [
    {'name': 'Wheat', 'price': '₹2,150/quintal', 'change': '+2.5%'},
    {'name': 'Bajra', 'price': '₹1,850/quintal', 'change': '-1.2%'},
    {'name': 'Rice', 'price': '₹2,340/quintal', 'change': '+3.8%'},
    {'name': 'Corn', 'price': '₹1,920/quintal', 'change': '+1.5%'},
    {'name': 'Barley', 'price': '₹1,680/quintal', 'change': '-0.8%'},
    {'name': 'Soybean', 'price': '₹4,250/quintal', 'change': '+4.2%'},
    {'name': 'Cotton', 'price': '₹5,890/quintal', 'change': '+2.1%'},
    {'name': 'Sugarcane', 'price': '₹350/quintal', 'change': '+0.5%'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAnimations();
    _startPriceRotation();
    _loadWeatherData();
    _startWeatherTimer();
    _searchFocusNode.addListener(_onSearchFocusChange);
    _loadUserData();
  }

  // Load user data from Firebase
  Future<void> _loadUserData() async {
    try {
      currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            userData = userDoc.data();
            final firstName = userData?['firstName'] ?? '';
            final lastName = userData?['lastName'] ?? '';
            userDisplayName = firstName.isNotEmpty
                ? '$firstName${lastName.isNotEmpty ? ' $lastName' : ''}'
                : 'Farmer';
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  void _initializeAnimations() {
    _priceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _priceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _priceAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _searchAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _onSearchFocusChange() {
    if (_searchFocusNode.hasFocus) {
      _searchAnimationController.forward();
    } else {
      _searchAnimationController.reverse();
    }
  }

  void _startPriceRotation() {
    _priceTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          _currentCropIndex = (_currentCropIndex + 1) % _crops.length;
        });
        _priceAnimationController.reset();
        _priceAnimationController.forward();
      }
    });
    _priceAnimationController.forward();
  }

  void _startWeatherTimer() {
    _weatherTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
      if (mounted) {
        _loadWeatherData();
      }
    });
  }

  Future<void> _loadWeatherData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingWeather = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 2));

      final random = Random();
      final temperatures = [25, 26, 27, 28, 29, 30, 31, 32, 33];
      final conditions = [
        {'name': 'Sunny', 'icon': Icons.wb_sunny},
        {'name': 'Partly Cloudy', 'icon': Icons.wb_cloudy},
        {'name': 'Cloudy', 'icon': Icons.cloud},
        {'name': 'Rainy', 'icon': Icons.grain},
      ];

      final selectedCondition = conditions[random.nextInt(conditions.length)];
      final temperature = temperatures[random.nextInt(temperatures.length)];

      if (mounted) {
        setState(() {
          _weatherData = {
            'temperature': temperature.toString(),
            'condition': selectedCondition['name'],
            'icon': selectedCondition['icon'],
            'humidity': '${55 + random.nextInt(20)}',
            'windSpeed': '${8 + random.nextInt(10)}',
            'feelsLike': '${temperature + random.nextInt(5)}',
            'uvIndex': '${5 + random.nextInt(5)}',
            'pressure': '${1010 + random.nextInt(10)}',
            'visibility': '${8 + random.nextInt(4)}',
          };
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingWeather = false;
        });
      }
    }
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.search, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('Searching for: "$query"'),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );

    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _searchSuggestions.clear();
    });
  }

  void _updateSearchSuggestions(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchSuggestions.clear();
      });
      return;
    }

    final suggestions = _allSearchItems
        .where((item) => item.toLowerCase().contains(query.toLowerCase()))
        .take(5)
        .toList();

    setState(() {
      _searchSuggestions = suggestions;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _priceTimer.cancel();
    _weatherTimer.cancel();
    _priceAnimationController.dispose();
    _searchAnimationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildModernAppBar(context, textTheme),
              SliverPadding(
                padding: EdgeInsets.all(isTablet ? 24 : 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPremiumGreetingCard(context),
                      const SizedBox(height: 24),
                      _buildAdvancedSearchBar(context),
                      const SizedBox(height: 32),
                      _buildEnhancedQuickStats(context),
                      const SizedBox(height: 40),
                      _buildSectionHeader(context, 'Explore Features'),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isTablet ? 3 : 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.88,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildPremiumFeatureCard(context, index),
                    childCount: 6,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
            ],
          ),
          if (_searchSuggestions.isNotEmpty) _buildSearchSuggestions(context),
        ],
      ),
      drawer: _buildPremiumDrawer(context),
    );
  }

  Widget _buildModernAppBar(BuildContext context, TextTheme textTheme) {
    return SliverAppBar(
      expandedHeight: 300,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: Builder(
        builder: (context) => Container(
          margin: const EdgeInsets.only(left: 16, top: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'FarmTech',
          style: textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            shadows: [
              Shadow(
                offset: const Offset(0, 2),
                blurRadius: 8,
                color: Colors.black.withOpacity(0.6),
              ),
            ],
          ),
        ),
        centerTitle: true,
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade900,
                    Colors.green.shade700,
                    Colors.green.shade500,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/home_page.jpg'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black38,
                    BlendMode.darken,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.shade900.withOpacity(0.7),
                    Colors.transparent,
                    Colors.green.shade800.withOpacity(0.5),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            ...List.generate(6, (index) => _buildFloatingParticle(index)),
          ],
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.notifications, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('No new notifications'),
                    ],
                  ),
                  backgroundColor: Colors.green.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {
              try {
                Navigator.pushNamed(context, '/settings');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.settings, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Settings page coming soon!'),
                      ],
                    ),
                    backgroundColor: Colors.blue.shade600,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundColor: Colors.green,
                radius: 18,
                child: Text(
                  _getInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _getInitials() {
    if (userData != null) {
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';

      String initials = '';
      if (firstName.isNotEmpty) initials += firstName[0].toUpperCase();
      if (lastName.isNotEmpty) initials += lastName[0].toUpperCase();

      return initials.isNotEmpty ? initials : 'F';
    }
    return 'F';
  }

  Widget _buildFloatingParticle(int index) {
    final random = Random(index);
    final size = 4.0 + random.nextDouble() * 8;
    final left = random.nextDouble() * 300;
    final top = 80 + random.nextDouble() * 180;

    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(size / 2),
        ),
      ),
    );
  }

  Widget _buildPremiumGreetingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade800,
            Colors.green.shade600,
            Colors.green.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getGreeting(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.95),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Welcome back, $userDisplayName!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ready to grow your farm today?',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: const Icon(Icons.eco, color: Colors.white, size: 48),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning!';
    if (hour < 17) return 'Good Afternoon!';
    return 'Good Evening!';
  }

  Widget _buildAdvancedSearchBar(BuildContext context) {
    return AnimatedBuilder(
      animation: _searchAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            decoration: InputDecoration(
              hintText: 'Search crops, techniques, market prices...',
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 16),
              prefixIcon: Container(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.search_rounded,
                  color: Colors.green.shade600,
                  size: 24,
                ),
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: Colors.grey.shade500,
                        size: 20,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchSuggestions.clear();
                        });
                      },
                    ),
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.mic_rounded,
                      color: Colors.green.shade600,
                      size: 20,
                    ),
                  ),
                ],
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.grey.shade200, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.green.shade400, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
            ),
            style: const TextStyle(fontSize: 16),
            onChanged: _updateSearchSuggestions,
            onSubmitted: _performSearch,
          ),
        );
      },
    );
  }

  Widget _buildSearchSuggestions(BuildContext context) {
    return Positioned(
      top: 420,
      left: 16,
      right: 16,
      child: Material(
        elevation: 12,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 250),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _searchSuggestions.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(
                  Icons.search,
                  color: Colors.grey.shade400,
                  size: 20,
                ),
                title: Text(
                  _searchSuggestions[index],
                  style: const TextStyle(fontSize: 15),
                ),
                onTap: () {
                  _performSearch(_searchSuggestions[index]);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedQuickStats(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PremiumWeatherCard(
            weatherData: _weatherData,
            isLoading: _isLoadingWeather,
            onRefresh: _loadWeatherData,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedBuilder(
            animation: _priceAnimation,
            builder: (context, child) {
              final crop = _crops[_currentCropIndex];
              return Transform.scale(
                scale: 0.95 + (_priceAnimation.value * 0.05),
                child: _PremiumMarketCard(
                  crop: crop,
                  animation: _priceAnimation,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 28,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade600, Colors.green.shade400],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('View all features coming soon!'),
                backgroundColor: Colors.green.shade600,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
          icon: Icon(
            Icons.arrow_forward,
            size: 18,
            color: Colors.green.shade600,
          ),
          label: Text(
            'View All',
            style: TextStyle(
              color: Colors.green.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumFeatureCard(BuildContext context, int index) {
    final features = [
      {
        'title': 'Agricultural\nTechniques',
        'subtitle': 'Modern farming methods',
        'icon': Icons.school_rounded,
        'gradient': [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
        'route': '/techniques',
      },
      {
        'title': 'Soil Test\nReport',
        'subtitle': 'Analyze soil health',
        'icon': Icons.science_rounded,
        'gradient': [const Color(0xFF2196F3), const Color(0xFF1565C0)],
        'route': '/soil-test',
      },
      {
        'title': 'Crop\nRecommendations',
        'subtitle': 'AI-powered suggestions',
        'icon': Icons.eco_rounded,
        'gradient': [const Color(0xFF9C27B0), const Color(0xFF7B1FA2)],
        'route': '/crop-recommendations',
      },
      {
        'title': 'Market\nPrices',
        'subtitle': 'Real-time pricing',
        'icon': Icons.trending_up_rounded,
        'gradient': [const Color(0xFFFF9800), const Color(0xFFEF6C00)],
        'route': '/market-prices',
      },
      {
        'title': 'Government\nSchemes',
        'subtitle': 'Financial assistance',
        'icon': Icons.account_balance_rounded,
        'gradient': [const Color(0xFFF44336), const Color(0xFFD32F2F)],
        'route': '/schemes',
      },
      {
        'title': 'Data\nVisualizations',
        'subtitle': 'Analytics dashboard',
        'icon': Icons.bar_chart_rounded,
        'gradient': [const Color(0xFF607D8B), const Color(0xFF455A64)],
        'route': '/visualizations',
      },
    ];

    final feature = features[index];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            try {
              Navigator.pushNamed(context, feature['route'] as String);
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(
                        feature['icon'] as IconData,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('Opening ${feature['title']}...'),
                    ],
                  ),
                  backgroundColor: (feature['gradient'] as List<Color>)[0],
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: feature['gradient'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: (feature['gradient'] as List<Color>)[0]
                            .withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    feature['icon'] as IconData,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  feature['title'] as String,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  feature['subtitle'] as String,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumDrawer(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade800, Colors.green.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(24),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.green,
                        child: Text(
                          _getInitials(),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Welcome, $userDisplayName!',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tap to view profile',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isActive: true,
                  onTap: () => Navigator.pop(context),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.school_rounded,
                  label: 'Agricultural Techniques',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/techniques',
                    'Agricultural Techniques',
                  ),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.science_rounded,
                  label: 'Soil Test Report',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/soil-test',
                    'Soil Test Report',
                  ),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.eco_rounded,
                  label: 'Crop Recommendations',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/crop-recommendations',
                    'Crop Recommendations',
                  ),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.trending_up_rounded,
                  label: 'Market Prices',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/market-prices',
                    'Market Prices',
                  ),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.account_balance_rounded,
                  label: 'Government Schemes',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/schemes',
                    'Government Schemes',
                  ),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.bar_chart_rounded,
                  label: 'Data Visualizations',
                  onTap: () => _navigateFromDrawer(
                    context,
                    '/visualizations',
                    'Data Visualizations',
                  ),
                ),
                const Divider(height: 32, indent: 20, endIndent: 20),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  onTap: () =>
                      _navigateFromDrawer(context, '/settings', 'Settings'),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.help_outline_rounded,
                  label: 'Help & Support',
                  onTap: () =>
                      _navigateFromDrawer(context, '/help', 'Help & Support'),
                ),
                _buildPremiumDrawerItem(
                  context,
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  onTap: () {
                    Navigator.pop(context);
                    _showLogoutDialog(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateFromDrawer(
    BuildContext context,
    String route,
    String featureName,
  ) {
    Navigator.pop(context);
    try {
      Navigator.pushNamed(context, route);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('$featureName coming soon!'),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Widget _buildPremiumDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isActive ? Colors.green.shade100 : Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isActive ? Colors.green.shade700 : Colors.green.shade600,
            size: 22,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? Colors.green.shade700 : Colors.grey.shade700,
            fontSize: 15,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: isActive ? Colors.green.shade50.withOpacity(0.5) : null,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.red.shade600),
              const SizedBox(width: 12),
              const Text('Logout'),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from FarmTech?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error logging out: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Weather Card Widget
class _PremiumWeatherCard extends StatelessWidget {
  final Map<String, dynamic> weatherData;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _PremiumWeatherCard({
    required this.weatherData,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade500, Colors.orange.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onRefresh,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        weatherData['icon'] as IconData,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weather',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          Text(
                            weatherData['condition'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      Icon(
                        Icons.refresh,
                        color: Colors.white.withOpacity(0.7),
                        size: 16,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '${weatherData['temperature']}°C',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Feels ${weatherData['feelsLike']}°',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _WeatherDetail(
                      icon: Icons.water_drop,
                      value: '${weatherData['humidity']}%',
                      label: 'Humidity',
                    ),
                    const SizedBox(width: 16),
                    _WeatherDetail(
                      icon: Icons.air,
                      value: '${weatherData['windSpeed']} km/h',
                      label: 'Wind',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Weather Detail Widget
class _WeatherDetail extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _WeatherDetail({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white.withOpacity(0.8)),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Market Card Widget
class _PremiumMarketCard extends StatelessWidget {
  final Map<String, String> crop;
  final Animation<double> animation;

  const _PremiumMarketCard({required this.crop, required this.animation});

  @override
  Widget build(BuildContext context) {
    final isPositive = crop['change']!.startsWith('+');

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade500, Colors.green.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isPositive ? Icons.trending_up : Icons.trending_down,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        crop['name']!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isPositive
                              ? Colors.white.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          crop['change']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              crop['price']!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Market Price',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
