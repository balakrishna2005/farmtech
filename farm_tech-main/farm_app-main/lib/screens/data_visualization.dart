import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

class EnhancedDataVisualizationsPage extends StatefulWidget {
  const EnhancedDataVisualizationsPage({super.key});

  @override
  State<EnhancedDataVisualizationsPage> createState() =>
      _EnhancedDataVisualizationsPageState();
}

class _EnhancedDataVisualizationsPageState
    extends State<EnhancedDataVisualizationsPage> {
  String _selectedCrop = 'Rice';
  String _selectedRegion = 'North';
  String _selectedVisualization = 'Yield vs Rainfall';

  final List<String> _crops = ['Rice', 'Wheat', 'Cotton', 'Maize', 'Soybean'];
  final List<String> _regions = ['North', 'South', 'East', 'West', 'Central'];
  final List<String> _visualizations = [
    'Yield vs Rainfall',
    'Fertilizer vs Output',
    'Regional Performance',
    'Crop Diversification',
    'Price Volatility',
    'Supply vs Demand',
    'Soil Nutrients',
    'Export Growth',
    'Sowing Calendar',
    'Productivity Heat Map',
  ];

  // Enhanced color schemes for different crops
  final Map<String, List<Color>> _cropColors = {
    'Rice': [
      Color(0xFF2E7D32), // Dark Green
      Color(0xFF43A047), // Green
      Color(0xFF66BB6A), // Light Green
      Color(0xFF81C784), // Very Light Green
    ],
    'Wheat': [
      Color(0xFFF57F17), // Dark Yellow
      Color(0xFFF9A825), // Yellow
      Color(0xFFFFB300), // Light Yellow
      Color(0xFFFFCA28), // Very Light Yellow
    ],
    'Cotton': [
      Color(0xFF1565C0), // Dark Blue
      Color(0xFF1976D2), // Blue
      Color(0xFF1E88E5), // Light Blue
      Color(0xFF2196F3), // Very Light Blue
    ],
    'Maize': [
      Color(0xFF6A1B9A), // Dark Purple
      Color(0xFF8E24AA), // Purple
      Color(0xFF9C27B0), // Light Purple
      Color(0xFFAB47BC), // Very Light Purple
    ],
    'Soybean': [
      Color.fromARGB(255, 213, 213, 38), // Dark Red
      Color.fromARGB(255, 221, 235, 29), // Red
      Color.fromARGB(255, 213, 213, 23), // Light Red
      Color.fromARGB(255, 201, 203, 24), // Very Light Red
    ],
  };

  // Dynamic data generator based on crop and region
  Map<String, dynamic> _generateData() {
    final random = math.Random(
      _selectedCrop.hashCode + _selectedRegion.hashCode,
    );
    final cropIndex = _crops.indexOf(_selectedCrop);
    final regionIndex = _regions.indexOf(_selectedRegion);

    return {
      'yieldData': List.generate(
        12,
        (i) =>
            2.0 +
            (cropIndex * 0.5) +
            (regionIndex * 0.3) +
            (random.nextDouble() * 2.0),
      ),
      'rainfallData': List.generate(
        12,
        (i) =>
            50 +
            (regionIndex * 30) +
            (math.sin(i * math.pi / 6) * 40) +
            (random.nextDouble() * 50),
      ),
      'fertilizerData': List.generate(
        6,
        (i) =>
            40 +
            (cropIndex * 15) +
            (regionIndex * 10) +
            (random.nextDouble() * 30),
      ),
      'outputData': List.generate(
        6,
        (i) =>
            30 +
            (cropIndex * 12) +
            (regionIndex * 8) +
            (random.nextDouble() * 25),
      ),
      'priceData': List.generate(
        12,
        (i) =>
            2000 +
            (cropIndex * 500) +
            (regionIndex * 200) +
            (random.nextDouble() * 1000),
      ),
      'supplyData': List.generate(
        4,
        (i) =>
            40 +
            (cropIndex * 5) +
            (regionIndex * 3) +
            (random.nextDouble() * 15),
      ),
      'demandData': List.generate(
        4,
        (i) =>
            35 +
            (cropIndex * 4) +
            (regionIndex * 4) +
            (random.nextDouble() * 20),
      ),
      'nutrientData': {
        'nitrogen': List.generate(
          5,
          (i) =>
              25 +
              (cropIndex * 3) +
              (regionIndex * 2) +
              (random.nextDouble() * 15),
        ),
        'phosphorus': List.generate(
          5,
          (i) =>
              20 +
              (cropIndex * 2) +
              (regionIndex * 3) +
              (random.nextDouble() * 12),
        ),
        'potassium': List.generate(
          5,
          (i) =>
              30 +
              (cropIndex * 4) +
              (regionIndex * 2) +
              (random.nextDouble() * 18),
        ),
      },
      'exportGrowth': List.generate(
        5,
        (i) =>
            -10 +
            (cropIndex * 5) +
            (regionIndex * 3) +
            (random.nextDouble() * 25),
      ),
      'diversificationData': {
        'rice': 20 + (regionIndex * 5) + (random.nextDouble() * 15),
        'wheat': 15 + (regionIndex * 4) + (random.nextDouble() * 12),
        'cotton': 25 + (regionIndex * 3) + (random.nextDouble() * 10),
        'maize': 18 + (regionIndex * 6) + (random.nextDouble() * 8),
        'soybean': 12 + (regionIndex * 2) + (random.nextDouble() * 6),
        'others': 10 + (random.nextDouble() * 8),
      },
      'heatMapData': List.generate(
        25,
        (i) =>
            0.2 +
            (cropIndex * 0.15) +
            (regionIndex * 0.1) +
            (random.nextDouble() * 0.5),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enhanced Agricultural Analytics'),
        backgroundColor: _cropColors[_selectedCrop]![0],
        foregroundColor: Colors.white,
        elevation: 4,
        centerTitle: true,
      ),
      body: Container(
        color: Colors.white, // Clean white background
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildFilterSection(),
              const SizedBox(height: 24),
              _buildCombinationInfo(),
              const SizedBox(height: 16),
              _buildSelectedVisualization(),
              const SizedBox(height: 24),
              _buildInsightsCard(),
              const SizedBox(height: 24),
              _buildDataSummary(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildAnimatedDropdown(
                    value: _selectedCrop,
                    items: _crops,
                    label: 'Select Crop',
                    icon: Icons.agriculture,
                    onChanged: (value) =>
                        setState(() => _selectedCrop = value!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAnimatedDropdown(
                    value: _selectedRegion,
                    items: _regions,
                    label: 'Select Region',
                    icon: Icons.location_on,
                    onChanged: (value) =>
                        setState(() => _selectedRegion = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAnimatedDropdown(
              value: _selectedVisualization,
              items: _visualizations,
              label: 'Select Visualization Type',
              icon: Icons.analytics,
              onChanged: (value) =>
                  setState(() => _selectedVisualization = value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedDropdown({
    required String value,
    required List<String> items,
    required String label,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: _cropColors[_selectedCrop]![0]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color:
                        _cropColors[_selectedCrop]![items.indexOf(item) %
                            _cropColors[_selectedCrop]!.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(item),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildCombinationInfo() {
    final currentCombination =
        (_crops.indexOf(_selectedCrop) * 50) +
        (_regions.indexOf(_selectedRegion) * 10) +
        (_visualizations.indexOf(_selectedVisualization) + 1);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoChip(
              'Combination',
              '$currentCombination/250',
              Icons.layers,
            ),
            _buildInfoChip('Crop', _selectedCrop, Icons.eco),
            _buildInfoChip('Region', _selectedRegion, Icons.map),
            _buildInfoChip(
              'Chart',
              _selectedVisualization.split(' ')[0],
              Icons.bar_chart,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: _cropColors[_selectedCrop]![0], size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        Text(
          value,
          style: TextStyle(
            color: _cropColors[_selectedCrop]![0],
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedVisualization() {
    switch (_selectedVisualization) {
      case 'Yield vs Rainfall':
        return _buildYieldVsRainfallChart();
      case 'Fertilizer vs Output':
        return _buildFertilizerVsOutputChart();
      case 'Regional Performance':
        return _buildRegionalPerformanceChart();
      case 'Crop Diversification':
        return _buildCropDiversificationChart();
      case 'Price Volatility':
        return _buildPriceVolatilityChart();
      case 'Supply vs Demand':
        return _buildSupplyVsDemandChart();
      case 'Soil Nutrients':
        return _buildSoilNutrientsChart();
      case 'Export Growth':
        return _buildExportGrowthChart();
      case 'Sowing Calendar':
        return _buildSowingCalendarChart();
      case 'Productivity Heat Map':
        return _buildProductivityHeatMap();
      default:
        return _buildYieldVsRainfallChart();
    }
  }

  Widget _buildYieldVsRainfallChart() {
    final data = _generateData();
    final yieldData = data['yieldData'] as List<double>;
    final rainfallData = data['rainfallData'] as List<double>;

    return _buildChartCard(
      title: 'Crop Yield vs Rainfall Correlation',
      subtitle: 'Monthly correlation for $_selectedCrop in $_selectedRegion',
      icon: Icons.scatter_plot,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              drawHorizontalLine: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
              getDrawingVerticalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toStringAsFixed(1)} t/ha',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${(value * 20).toInt()}mm',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const months = [
                      'Jan',
                      'Feb',
                      'Mar',
                      'Apr',
                      'May',
                      'Jun',
                      'Jul',
                      'Aug',
                      'Sep',
                      'Oct',
                      'Nov',
                      'Dec',
                    ];
                    return Text(
                      months[value.toInt() % months.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            lineBarsData: [
              // Yield line
              LineChartBarData(
                spots: yieldData
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![0],
                barWidth: 4,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 6,
                        color: _cropColors[_selectedCrop]![0],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      _cropColors[_selectedCrop]![0].withOpacity(0.2),
                      _cropColors[_selectedCrop]![0].withOpacity(0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Rainfall line (scaled)
              LineChartBarData(
                spots: rainfallData
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value / 20))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![1],
                barWidth: 4,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 6,
                        color: _cropColors[_selectedCrop]![1],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFertilizerVsOutputChart() {
    final data = _generateData();
    final fertilizerData = data['fertilizerData'] as List<double>;
    final outputData = data['outputData'] as List<double>;

    return _buildChartCard(
      title: 'Fertilizer Usage vs Production Output',
      subtitle: 'Impact analysis for $_selectedCrop in $_selectedRegion',
      icon: Icons.bar_chart,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            barGroups: List.generate(6, (index) {
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: fertilizerData[index],
                    color: _cropColors[_selectedCrop]![0],
                    width: 25,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                  ),
                  BarChartRodData(
                    toY: outputData[index],
                    color: _cropColors[_selectedCrop]![2],
                    width: 25,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                  ),
                ],
              );
            }),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()} kg/ha',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const districts = [
                      'Dist-1',
                      'Dist-2',
                      'Dist-3',
                      'Dist-4',
                      'Dist-5',
                      'Dist-6',
                    ];
                    return Text(
                      districts[value.toInt() % districts.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegionalPerformanceChart() {
    final data = _generateData();
    final random = math.Random(_selectedCrop.hashCode);

    return _buildChartCard(
      title: 'Regional Performance Comparison',
      subtitle: 'Yield comparison across all regions for $_selectedCrop',
      icon: Icons.compare_arrows,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            barGroups: _regions.asMap().entries.map((entry) {
              final index = entry.key;
              final region = entry.value;
              final value = 3.0 + index * 0.5 + random.nextDouble() * 2.0;

              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: value,
                    color:
                        _cropColors[_selectedCrop]![index %
                            _cropColors[_selectedCrop]!.length],
                    width: 50,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                ],
              );
            }).toList(),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 60,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toStringAsFixed(1)} t/ha',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => Text(
                    _regions[value.toInt() % _regions.length],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCropDiversificationChart() {
    final data = _generateData();
    final diversificationData =
        data['diversificationData'] as Map<String, dynamic>;

    return _buildChartCard(
      title: 'Crop Diversification Index',
      subtitle: 'Distribution of crop types in $_selectedRegion',
      icon: Icons.donut_small,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: PieChart(
          PieChartData(
            sections: [
              PieChartSectionData(
                color: _cropColors['Rice']![0],
                value: diversificationData['rice'],
                title: 'Rice\n${diversificationData['rice'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: _cropColors['Wheat']![0],
                value: diversificationData['wheat'],
                title: 'Wheat\n${diversificationData['wheat'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: _cropColors['Cotton']![0],
                value: diversificationData['cotton'],
                title: 'Cotton\n${diversificationData['cotton'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: _cropColors['Maize']![0],
                value: diversificationData['maize'],
                title: 'Maize\n${diversificationData['maize'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: _cropColors['Soybean']![0],
                value: diversificationData['soybean'],
                title: 'Soybean\n${diversificationData['soybean'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              PieChartSectionData(
                color: Colors.grey[600]!,
                value: diversificationData['others'],
                title: 'Others\n${diversificationData['others'].toInt()}%',
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
            sectionsSpace: 4,
            centerSpaceRadius: 60,
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {},
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceVolatilityChart() {
    final data = _generateData();
    final priceData = data['priceData'] as List<double>;

    return _buildChartCard(
      title: 'Price Volatility Analysis',
      subtitle:
          'Price fluctuation patterns for $_selectedCrop in $_selectedRegion',
      icon: Icons.show_chart,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 60,
                  getTitlesWidget: (value, meta) => Text(
                    '₹${value.toInt()}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const months = [
                      'Jan',
                      'Feb',
                      'Mar',
                      'Apr',
                      'May',
                      'Jun',
                      'Jul',
                      'Aug',
                      'Sep',
                      'Oct',
                      'Nov',
                      'Dec',
                    ];
                    return Text(
                      months[value.toInt() % months.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: priceData
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![0],
                barWidth: 4,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 6,
                        color: _cropColors[_selectedCrop]![0],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      _cropColors[_selectedCrop]![0].withOpacity(0.2),
                      _cropColors[_selectedCrop]![0].withOpacity(0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupplyVsDemandChart() {
    final data = _generateData();
    final supplyData = data['supplyData'] as List<double>;
    final demandData = data['demandData'] as List<double>;

    return _buildChartCard(
      title: 'Supply vs Demand Analysis',
      subtitle: 'Market balance for $_selectedCrop in $_selectedRegion',
      icon: Icons.balance,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            barGroups: List.generate(4, (index) {
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: supplyData[index],
                    color: _cropColors[_selectedCrop]![0],
                    width: 30,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                  ),
                  BarChartRodData(
                    toY: demandData[index],
                    color: _cropColors[_selectedCrop]![2],
                    width: 30,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                  ),
                ],
              );
            }),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()} MT',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const quarters = ['Q1', 'Q2', 'Q3', 'Q4'];
                    return Text(
                      quarters[value.toInt() % quarters.length],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSoilNutrientsChart() {
    final data = _generateData();
    final nutrientData = data['nutrientData'] as Map<String, dynamic>;

    return _buildChartCard(
      title: 'Soil Nutrient Profile',
      subtitle: 'NPK levels across districts for $_selectedCrop cultivation',
      icon: Icons.eco,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()} ppm',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const districts = [
                      'Dist-1',
                      'Dist-2',
                      'Dist-3',
                      'Dist-4',
                      'Dist-5',
                    ];
                    return Text(
                      districts[value.toInt() % districts.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            lineBarsData: [
              // Nitrogen line
              LineChartBarData(
                spots: (nutrientData['nitrogen'] as List<double>)
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![0],
                barWidth: 3,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 4,
                        color: _cropColors[_selectedCrop]![0],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
              ),
              // Phosphorus line
              LineChartBarData(
                spots: (nutrientData['phosphorus'] as List<double>)
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![1],
                barWidth: 3,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 4,
                        color: _cropColors[_selectedCrop]![1],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
              ),
              // Potassium line
              LineChartBarData(
                spots: (nutrientData['potassium'] as List<double>)
                    .asMap()
                    .entries
                    .map((e) => FlSpot(e.key.toDouble(), e.value))
                    .toList(),
                isCurved: true,
                color: _cropColors[_selectedCrop]![2],
                barWidth: 3,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 4,
                        color: _cropColors[_selectedCrop]![2],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportGrowthChart() {
    final data = _generateData();
    final exportGrowth = data['exportGrowth'] as List<double>;

    return _buildChartCard(
      title: 'Export Growth Trends',
      subtitle: 'Year-over-year growth for $_selectedCrop exports',
      icon: Icons.trending_up,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            barGroups: exportGrowth.asMap().entries.map((entry) {
              final index = entry.key;
              final value = entry.value;

              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: value,
                    color: value >= 0
                        ? _cropColors[_selectedCrop]![0]
                        : Colors.red[400]!,
                    width: 40,
                    borderRadius: BorderRadius.vertical(
                      top: value >= 0 ? const Radius.circular(8) : Radius.zero,
                      bottom: value < 0
                          ? const Radius.circular(8)
                          : Radius.zero,
                    ),
                  ),
                ],
              );
            }).toList(),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()}%',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const years = ['2020', '2021', '2022', '2023', '2024'];
                    return Text(
                      years[value.toInt() % years.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) => FlLine(
                color: value == 0 ? Colors.black : Colors.grey[200]!,
                strokeWidth: value == 0 ? 2 : 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSowingCalendarChart() {
    final data = _generateData();
    final random = math.Random(_selectedCrop.hashCode);

    return _buildChartCard(
      title: 'Optimal Sowing Calendar',
      subtitle: 'Best planting times for $_selectedCrop in $_selectedRegion',
      icon: Icons.calendar_today,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: Colors.grey[200]!, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 60,
                  getTitlesWidget: (value, meta) => Text(
                    'Suitability\n${(value * 20).toInt()}%',
                    style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const months = [
                      'Jan',
                      'Feb',
                      'Mar',
                      'Apr',
                      'May',
                      'Jun',
                      'Jul',
                      'Aug',
                      'Sep',
                      'Oct',
                      'Nov',
                      'Dec',
                    ];
                    return Text(
                      months[value.toInt() % months.length],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(12, (index) {
                  // Generate sowing suitability based on crop type
                  double suitability = 0.5;
                  if (_selectedCrop == 'Rice') {
                    suitability = index >= 5 && index <= 7 ? 0.9 : 0.3;
                  } else if (_selectedCrop == 'Wheat') {
                    suitability = index >= 10 || index <= 1 ? 0.8 : 0.2;
                  } else if (_selectedCrop == 'Cotton') {
                    suitability = index >= 3 && index <= 5 ? 0.85 : 0.25;
                  }
                  suitability += (random.nextDouble() - 0.5) * 0.2;
                  return FlSpot(index.toDouble(), suitability);
                }),
                isCurved: true,
                color: _cropColors[_selectedCrop]![0],
                barWidth: 4,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                        radius: 6,
                        color: _cropColors[_selectedCrop]![0],
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      _cropColors[_selectedCrop]![0].withOpacity(0.2),
                      _cropColors[_selectedCrop]![0].withOpacity(0.05),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductivityHeatMap() {
    final data = _generateData();
    final heatMapData = data['heatMapData'] as List<double>;

    return _buildChartCard(
      title: 'Productivity Heat Map',
      subtitle: 'District-wise productivity matrix for $_selectedCrop',
      icon: Icons.grid_on,
      colors: _cropColors[_selectedCrop]!,
      child: SizedBox(
        height: 350,
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: 25,
          itemBuilder: (context, index) {
            final value = heatMapData[index];
            final intensity = (value * 255).toInt();
            final color = Color.fromARGB(
              255,
              _cropColors[_selectedCrop]![0].red,
              _cropColors[_selectedCrop]![0].green + (intensity ~/ 3),
              _cropColors[_selectedCrop]![0].blue,
            ).withOpacity(value);

            return Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Center(
                child: Text(
                  '${(value * 100).toInt()}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: value > 0.5 ? Colors.white : Colors.black,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required Widget child,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors[0].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: colors[0], size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors[0],
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsCard() {
    final data = _generateData();
    final yieldData = data['yieldData'] as List<double>;
    final avgYield = yieldData.reduce((a, b) => a + b) / yieldData.length;
    final maxYield = yieldData.reduce(math.max);
    final minYield = yieldData.reduce(math.min);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: _cropColors[_selectedCrop]![0],
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Key Insights',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _cropColors[_selectedCrop]![0],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInsightItem(
                    'Average Yield',
                    '${avgYield.toStringAsFixed(1)} t/ha',
                    Icons.trending_up,
                    _cropColors[_selectedCrop]![0],
                  ),
                ),
                Expanded(
                  child: _buildInsightItem(
                    'Peak Yield',
                    '${maxYield.toStringAsFixed(1)} t/ha',
                    Icons.arrow_upward,
                    _cropColors[_selectedCrop]![1],
                  ),
                ),
                Expanded(
                  child: _buildInsightItem(
                    'Low Yield',
                    '${minYield.toStringAsFixed(1)} t/ha',
                    Icons.arrow_downward,
                    _cropColors[_selectedCrop]![2],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cropColors[_selectedCrop]![0].withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _cropColors[_selectedCrop]![0].withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: _cropColors[_selectedCrop]![0],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Current analysis shows ${_selectedCrop.toLowerCase()} performance in ${_selectedRegion.toLowerCase()} region with ${(avgYield > 3.0 ? 'above' : 'below')} average productivity indicators.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDataSummary() {
    final data = _generateData();
    final currentCombination =
        (_crops.indexOf(_selectedCrop) * 50) +
        (_regions.indexOf(_selectedRegion) * 10) +
        (_visualizations.indexOf(_selectedVisualization) + 1);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.summarize,
                  color: _cropColors[_selectedCrop]![0],
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Data Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _cropColors[_selectedCrop]![0],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem('Active Filters', '3', Icons.filter_list),
                _buildSummaryItem(
                  'Data Points',
                  '${data['yieldData'].length * 2}',
                  Icons.scatter_plot,
                ),
                _buildSummaryItem(
                  'Combination',
                  '$currentCombination',
                  Icons.tune,
                ),
                _buildSummaryItem('Charts', '10', Icons.bar_chart),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cropColors[_selectedCrop]![0].withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.update, color: _cropColors[_selectedCrop]![0]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Data refreshes automatically when filters change. Current view: ${_selectedVisualization} for ${_selectedCrop} in ${_selectedRegion}.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _cropColors[_selectedCrop]![0].withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: _cropColors[_selectedCrop]![0], size: 20),
        ),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _cropColors[_selectedCrop]![0],
          ),
        ),
      ],
    );
  }
}
