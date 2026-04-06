import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:url_launcher/url_launcher.dart';

class TechniquesPage extends StatefulWidget {
  const TechniquesPage({super.key});

  @override
  State<TechniquesPage> createState() => _TechniquesPageState();
}

class _TechniquesPageState extends State<TechniquesPage> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Irrigation',
    'Soil',
    'Organic',
    'Pest Control',
    'Harvesting',
  ];

  final List<Map<String, dynamic>> _techniques = [
    {
      'title': 'Drip Irrigation System',
      'category': 'Irrigation',
      'image': 'assets/images/irrigation.jpg',
      'duration': '15:30',
      'description': 'Learn efficient water management techniques',
      'views': '12.3k',
      'level': 'Beginner',
      'videoUrl': 'https://www.youtube.com/watch?v=3C9hePUekXc',
    },
    {
      'title': 'Organic Composting',
      'category': 'Organic',
      'image': 'assets/images/compost.webp',
      'duration': '20:45',
      'description': 'Create nutrient-rich compost for your crops',
      'views': '8.7k',
      'level': 'Intermediate',
      'videoUrl': 'https://www.youtube.com/watch?v=Fc3mtdZzNOs',
    },
    {
      'title': 'Soil pH Testing',
      'category': 'Soil',
      'image': 'assets/images/soil_test.jpg',
      'duration': '12:20',
      'description': 'Test and improve your soil quality',
      'views': '15.2k',
      'level': 'Beginner',
      'videoUrl': 'https://www.youtube.com/watch?v=GfoTHVGnxJk',
    },
    {
      'title': 'Natural Pest Control',
      'category': 'Pest Control',
      'image': 'assets/images/pest_control.jpg',
      'duration': '18:15',
      'description': 'Eco-friendly pest management solutions',
      'views': '9.8k',
      'level': 'Advanced',
      'videoUrl': 'https://www.youtube.com/watch?v=duZDslt8PFI',
    },
    {
      'title': 'Precision Harvesting',
      'category': 'Harvesting',
      'image': 'assets/images/harvesting.jpg',
      'duration': '25:00',
      'description': 'Maximize yield with proper harvesting techniques',
      'views': '11.5k',
      'level': 'Intermediate',
      'videoUrl': 'https://www.youtube.com/watch?v=q5ohU8KoCA4',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agricultural Techniques'),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildCategoryFilter(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              itemBuilder: (context, index) =>
                  _buildTechniqueCard(_filteredTechniques[index]),
              childCount: _filteredTechniques.length,
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learn Modern Techniques',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Improve your farming with expert guidance',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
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
            child: const Icon(
              Icons.play_circle_outline,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                _selectedCategory = selected ? category : 'All';
              });
            },
            labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: isSelected ? Colors.white : null,
            ),
            selectedColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Colors.grey.shade100,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTechniqueCard(Map<String, dynamic> technique) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(technique['image'], fit: BoxFit.cover),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    technique['duration'],
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
              // Play button overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: const Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 50,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(
                          technique['category'],
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        technique['category'],
                        style: TextStyle(
                          color: _getCategoryColor(technique['category']),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.remove_red_eye, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          technique['views'],
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  technique['title'],
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  technique['description'],
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Chip(
                      label: Text(technique['level']),
                      backgroundColor: _getLevelColor(technique['level']),
                      labelStyle: const TextStyle(fontSize: 12),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => _launchVideo(technique['videoUrl']),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        minimumSize: const Size(0, 32),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: const Text('Watch'),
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

  // Function to launch YouTube video
  Future<void> _launchVideo(String videoUrl) async {
    try {
      final Uri url = Uri.parse(videoUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(
          url,
          mode:
              LaunchMode.externalApplication, // Opens in YouTube app or browser
        );
      } else {
        // Show error message if URL cannot be launched
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cannot open video: $videoUrl'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Handle any errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening video: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Irrigation':
        return Colors.blue;
      case 'Soil':
        return Colors.brown;
      case 'Organic':
        return Colors.green;
      case 'Pest Control':
        return Colors.red;
      case 'Harvesting':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'Beginner':
        return Colors.green.shade100;
      case 'Intermediate':
        return Colors.blue.shade100;
      case 'Advanced':
        return Colors.purple.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  List<Map<String, dynamic>> get _filteredTechniques {
    return _selectedCategory == 'All'
        ? _techniques
        : _techniques
              .where((tech) => tech['category'] == _selectedCategory)
              .toList();
  }
}
