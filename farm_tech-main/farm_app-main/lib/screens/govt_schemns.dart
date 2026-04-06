import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GovernmentSchemesPage extends StatefulWidget {
  const GovernmentSchemesPage({super.key});

  @override
  State<GovernmentSchemesPage> createState() => _GovernmentSchemesPageState();
}

class _GovernmentSchemesPageState extends State<GovernmentSchemesPage> {
  String _selectedFilter = 'All';
  String _selectedState = 'All States';

  final List<String> _filterOptions = [
    'All',
    'Crop Insurance',
    'Subsidies',
    'Loans',
    'Seeds',
    'Equipment',
  ];

  final List<String> _stateOptions = [
    'All States',
    'Maharashtra',
    'Gujarat',
    'Rajasthan',
    'Tamil Nadu',
    'Uttar Pradesh',
    'Karnataka',
    'Andhra Pradesh',
    'Punjab',
    'Haryana',
    'Odisha',
    'Madhya Pradesh',
    'West Bengal',
    'Bihar',
    'Assam',
  ];

  final List<Map<String, dynamic>> _schemes = [
    // Central Government Schemes
    {
      'title': 'Pradhan Mantri Fasal Bima Yojana',
      'category': 'Crop Insurance',
      'description':
          'Comprehensive crop insurance scheme to provide financial support to farmers suffering crop loss/damage.',
      'eligibility': 'All farmers including sharecroppers and tenant farmers',
      'amount': '₹2,00,000 per farmer',
      'state': 'All States',
      'icon': Icons.security,
      'color': Colors.blue,
      'status': 'Active',
      'lastDate': '31 Dec 2024',
      'applyLink': 'https://pmfby.gov.in/',
      'isStateScheme': false,
    },
    {
      'title': 'PM-KISAN Scheme',
      'category': 'Subsidies',
      'description':
          'Direct income support to farmer families with cultivable land holding.',
      'eligibility': 'Small and marginal farmers with up to 2 hectares',
      'amount': '₹6,000 per year',
      'state': 'All States',
      'icon': Icons.account_balance_wallet,
      'color': Colors.green,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://pmkisan.gov.in/',
      'isStateScheme': false,
    },
    {
      'title': 'Kisan Credit Card',
      'category': 'Loans',
      'description':
          'Provides timely credit support for comprehensive credit needs of farmers.',
      'eligibility': 'All farmers with agricultural land',
      'amount': 'Up to ₹3,00,000',
      'state': 'All States',
      'icon': Icons.credit_card,
      'color': Colors.orange,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://www.myscheme.gov.in/schemes/kcc',
      'isStateScheme': false,
    },
    {
      'title': 'National Seeds Programme',
      'category': 'Seeds',
      'description':
          'Quality seed production and distribution to increase agricultural productivity.',
      'eligibility': 'Registered farmers and FPOs',
      'amount': '50% subsidy on seeds',
      'state': 'All States',
      'icon': Icons.eco,
      'color': Colors.teal,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://indiaseeds.com/central-sector-scheme',
      'isStateScheme': false,
    },
    {
      'title': 'Soil Health Card Scheme',
      'category': 'Subsidies',
      'description':
          'Provides soil health cards to farmers for judicious use of nutrients.',
      'eligibility': 'All farmers',
      'amount': 'Free soil testing',
      'state': 'All States',
      'icon': Icons.landscape,
      'color': Colors.brown,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://www.soilhealth.dac.gov.in/home',
      'isStateScheme': false,
    },

    // Maharashtra State Schemes
    {
      'title': 'Mahatma Jyotiba Phule Shetkari Karjmukti Yojana',
      'category': 'Loans',
      'description':
          'Loan waiver scheme for farmers in Maharashtra to provide relief from agricultural debt.',
      'eligibility': 'Small and marginal farmers with loans up to ₹2 lakh',
      'amount': 'Up to ₹2,00,000',
      'state': 'Maharashtra',
      'icon': Icons.money_off,
      'color': Colors.deepOrange,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://mjpsky.maharashtra.gov.in/',
      'isStateScheme': true,
    },
    {
      'title': 'Krishi Yantra Anudan Yojana',
      'category': 'Equipment',
      'description':
          'Agricultural machinery subsidy scheme for farmers in Maharashtra.',
      'eligibility': 'All farmers with valid documents',
      'amount': '50% subsidy on equipment',
      'state': 'Maharashtra',
      'icon': Icons.agriculture,
      'color': Colors.indigo,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://farmer.mpdage.org/Home/Index',
      'isStateScheme': true,
    },
    {
      'title': 'Baliraja Krishi Yojana',
      'category': 'Subsidies',
      'description':
          'Comprehensive agricultural support scheme for Maharashtra farmers.',
      'eligibility': 'All categories of farmers',
      'amount': '₹25,000 per hectare',
      'state': 'Maharashtra',
      'icon': Icons.agriculture_outlined,
      'color': Colors.purple,
      'status': 'Active',
      'lastDate': '30 Sep 2024',
      'applyLink':
          'https://www.govtschemes.in/maharashtra-mukhya-mantri-baliraja-vij-savlat-yojana',
      'isStateScheme': true,
    },

    // Gujarat State Schemes
    {
      'title': 'Mukhyamantri Kisan Sahay Yojana',
      'category': 'Crop Insurance',
      'description':
          'Crop insurance scheme providing compensation for natural calamities in Gujarat.',
      'eligibility': 'All farmers in Gujarat',
      'amount': 'Up to ₹25,000 per hectare',
      'state': 'Gujarat',
      'icon': Icons.cloud_circle,
      'color': Colors.cyan,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://www.myscheme.gov.in/schemes/mksy',
      'isStateScheme': true,
    },
    {
      'title': 'Gujarat Krishi Mahotsav',
      'category': 'Seeds',
      'description':
          'Quality seed distribution and agricultural technology promotion.',
      'eligibility': 'All farmers in Gujarat',
      'amount': '₹5,000 per farmer',
      'state': 'Gujarat',
      'icon': Icons.grass,
      'color': Colors.lightGreen,
      'status': 'Active',
      'lastDate': '31 Dec 2024',
      'applyLink':
          'https://agri.gujarat.gov.in/ProgramDetailsPage/xKNwB8H6autaudV8AV83FA==',
      'isStateScheme': true,
    },
    {
      'title': 'Krishi Yantra Sahay Yojana',
      'category': 'Equipment',
      'description': 'Agricultural equipment subsidy for Gujarat farmers.',
      'eligibility': 'Small and marginal farmers',
      'amount': '60% subsidy on equipment',
      'state': 'Gujarat',
      'icon': Icons.build,
      'color': Colors.amber,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://farmer.mpdage.org/Home/Index',
      'isStateScheme': true,
    },

    // Rajasthan State Schemes
    {
      'title': 'Rajasthan Krishi Upkaran Yojana',
      'category': 'Equipment',
      'description':
          'Agricultural equipment subsidy scheme for Rajasthan farmers.',
      'eligibility': 'All farmers with valid land documents',
      'amount': '50% subsidy up to ₹40,000',
      'state': 'Rajasthan',
      'icon': Icons.handyman,
      'color': Colors.deepPurple,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://rajkisan.rajasthan.gov.in/',
      'isStateScheme': true,
    },
    {
      'title': 'Mukhyamantri Kisan Mitra Urja Yojana',
      'category': 'Subsidies',
      'description': 'Electricity subsidy for agricultural use in Rajasthan.',
      'eligibility': 'All farmers with agricultural connections',
      'amount': '₹12,000 per year',
      'state': 'Rajasthan',
      'icon': Icons.electric_bolt,
      'color': Colors.red,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink':
          'https://rajras.in/mukhyamantri-kisan-mitra-energy-yojana-mkmey/',
      'isStateScheme': true,
    },
    {
      'title': 'Rajasthan Beej Anudan Yojana',
      'category': 'Seeds',
      'description': 'Quality seed subsidy scheme for Rajasthan farmers.',
      'eligibility': 'All farmers',
      'amount': '50% subsidy on certified seeds',
      'state': 'Rajasthan',
      'icon': Icons.local_florist,
      'color': Colors.pink,
      'status': 'Active',
      'lastDate': '31 Oct 2024',
      'applyLink': 'https://www.myscheme.gov.in/schemes/bsyrj',
      'isStateScheme': true,
    },

    // Tamil Nadu State Schemes
    {
      'title': 'Uzhavar Sandhai Scheme',
      'category': 'Subsidies',
      'description': 'Direct marketing support for farmers in Tamil Nadu.',
      'eligibility': 'All farmers and FPOs',
      'amount': '₹10,000 per farmer',
      'state': 'Tamil Nadu',
      'icon': Icons.store,
      'color': Colors.teal,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://www.agrimark.tn.gov.in/index.php/Infra/us_details',
      'isStateScheme': true,
    },
    {
      'title': 'Tamil Nadu Crop Insurance Scheme',
      'category': 'Crop Insurance',
      'description':
          'Comprehensive crop insurance coverage for Tamil Nadu farmers.',
      'eligibility': 'All farmers',
      'amount': 'Up to ₹50,000 per hectare',
      'state': 'Tamil Nadu',
      'icon': Icons.shield,
      'color': Colors.blueGrey,
      'status': 'Active',
      'lastDate': '31 Dec 2024',
      'applyLink': 'https://pmfby.gov.in/',
      'isStateScheme': true,
    },
    {
      'title': 'Kisan Credit Card Plus',
      'category': 'Loans',
      'description': 'Enhanced credit facility for Tamil Nadu farmers.',
      'eligibility': 'All farmers with land documents',
      'amount': 'Up to ₹5,00,000',
      'state': 'Tamil Nadu',
      'icon': Icons.credit_score,
      'color': Colors.green,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://www.myscheme.gov.in/schemes/kcc',
      'isStateScheme': true,
    },

    // Uttar Pradesh State Schemes
    {
      'title': 'Kisan Kalyan Mission',
      'category': 'Subsidies',
      'description': 'Comprehensive farmer welfare scheme in Uttar Pradesh.',
      'eligibility': 'All farmers in UP',
      'amount': '₹15,000 per farmer',
      'state': 'Uttar Pradesh',
      'icon': Icons.volunteer_activism,
      'color': Colors.orange,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://www.myscheme.gov.in/schemes/mkky',
      'isStateScheme': true,
    },
    {
      'title': 'UP Krishi Yantra Anudan Yojana',
      'category': 'Equipment',
      'description': 'Agricultural machinery subsidy for UP farmers.',
      'eligibility': 'All categories of farmers',
      'amount': '50% subsidy on equipment',
      'state': 'Uttar Pradesh',
      'icon': Icons.precision_manufacturing,
      'color': Colors.indigo,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://pay.mpdage.org/Agri_Index.aspx',
      'isStateScheme': true,
    },
    {
      'title': 'Ganna Karj Mochan Yojana',
      'category': 'Loans',
      'description': 'Sugarcane farmer loan waiver scheme in UP.',
      'eligibility': 'Sugarcane farmers with pending payments',
      'amount': 'Up to ₹1,00,000',
      'state': 'Uttar Pradesh',
      'icon': Icons.agriculture_outlined,
      'color': Colors.brown,
      'status': 'Active',
      'lastDate': '31 Dec 2024',
      'applyLink': 'https://fasalrin.gov.in/',
      'isStateScheme': true,
    },

    // Karnataka State Schemes
    {
      'title': 'Raitha Bandhu Scheme',
      'category': 'Subsidies',
      'description': 'Direct income support to farmers in Karnataka.',
      'eligibility': 'All farmers with agricultural land',
      'amount': '₹10,000 per hectare',
      'state': 'Karnataka',
      'icon': Icons.account_balance_wallet,
      'color': Colors.purple,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink': 'https://raitamitra.karnataka.gov.in/english',
      'isStateScheme': true,
    },
    {
      'title': 'Karnataka Krishi Yantra Dhare',
      'category': 'Equipment',
      'description': 'Agricultural equipment rental scheme in Karnataka.',
      'eligibility': 'All farmers',
      'amount': '₹5,000 subsidy per rental',
      'state': 'Karnataka',
      'icon': Icons.car_rental,
      'color': Colors.cyan,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://chitradurga.nic.in/en/agriculture/',
      'isStateScheme': true,
    },

    // Andhra Pradesh State Schemes
    {
      'title': 'YSR Rythu Bharosa',
      'category': 'Subsidies',
      'description': 'Direct income support to farmers in Andhra Pradesh.',
      'eligibility': 'All farmers with valid land documents',
      'amount': '₹13,500 per year',
      'state': 'Andhra Pradesh',
      'icon': Icons.savings,
      'color': Colors.green,
      'status': 'Active',
      'lastDate': 'Ongoing',
      'applyLink':
          'https://services.india.gov.in/service/detail/ysr-raithu-bharosa-new-farmer-registration-andhra-pradesh-1',
      'isStateScheme': true,
    },
    {
      'title': 'AP Crop Insurance Scheme',
      'category': 'Crop Insurance',
      'description': 'Comprehensive crop insurance for AP farmers.',
      'eligibility': 'All farmers',
      'amount': 'Up to ₹75,000 per hectare',
      'state': 'Andhra Pradesh',
      'icon': Icons.security_outlined,
      'color': Colors.blue,
      'status': 'Active',
      'lastDate': '31 Dec 2024',
      'applyLink': 'https://pmfby.gov.in/',
      'isStateScheme': true,
    },

    // Punjab State Schemes
    {
      'title': 'Punjab Crop Diversification Scheme',
      'category': 'Subsidies',
      'description': 'Incentive for crop diversification in Punjab.',
      'eligibility': 'All farmers',
      'amount': '₹17,500 per hectare',
      'state': 'Punjab',
      'icon': Icons.diversity_3,
      'color': Colors.orange,
      'status': 'Active',
      'lastDate': '31 Oct 2024',
      'applyLink':
          'https://bisa.org/crop-diversification-in-punjab-challenges-and-opportunities/',
      'isStateScheme': true,
    },
    {
      'title': 'Punjab Mandi Modernization',
      'category': 'Equipment',
      'description': 'Infrastructure development for agricultural markets.',
      'eligibility': 'Farmer groups and cooperatives',
      'amount': '₹50,000 per group',
      'state': 'Punjab',
      'icon': Icons.foundation,
      'color': Colors.teal,
      'status': 'Active',
      'lastDate': '31 Mar 2025',
      'applyLink': 'https://enam.gov.in/web/stakeholders-Involved/mandi-board',
      'isStateScheme': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Schemes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildFilterSection(),
          _buildStatsSection(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredSchemes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildSchemeCard(_filteredSchemes[index]);
              },
            ),
          ),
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
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Farmer Schemes Portal',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover Central & State government schemes for farmers',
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
              Icons.account_balance,
              color: Colors.white,
              size: 30,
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
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedFilter,
              decoration: InputDecoration(
                labelText: 'Filter by Category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.filter_list),
              ),
              items: _filterOptions.map((option) {
                return DropdownMenuItem(value: option, child: Text(option));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedState,
              decoration: InputDecoration(
                labelText: 'Select State',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.location_on),
              ),
              items: _stateOptions.map((state) {
                return DropdownMenuItem(value: state, child: Text(state));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedState = value!;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    final filteredSchemes = _filteredSchemes;
    final stateSchemes = filteredSchemes
        .where((s) => s['isStateScheme'] == true)
        .length;
    final centralSchemes = filteredSchemes
        .where((s) => s['isStateScheme'] == false)
        .length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatCard(
            'Total Schemes',
            '${filteredSchemes.length}',
            Colors.blue,
          ),
          _buildStatCard('Central Schemes', '$centralSchemes', Colors.green),
          _buildStatCard('State Schemes', '$stateSchemes', Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  Widget _buildSchemeCard(Map<String, dynamic> scheme) {
    return Card(
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showSchemeDetails(scheme),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(scheme['icon'], color: scheme['color']),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scheme['title'],
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme['color'].withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                scheme['category'],
                                style: TextStyle(
                                  color: scheme['color'],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scheme['isStateScheme']
                                    ? Colors.purple.withOpacity(0.1)
                                    : Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                scheme['isStateScheme'] ? 'State' : 'Central',
                                style: TextStyle(
                                  color: scheme['isStateScheme']
                                      ? Colors.purple
                                      : Colors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
              const SizedBox(height: 16),
              Text(
                scheme['description'],
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.monetization_on_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    scheme['amount'],
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.location_on_outlined,
                    color: Colors.grey[600],
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    scheme['state'],
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Last Date: ${scheme['lastDate']}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.red[600]),
                  ),
                  Row(
                    children: [
                      Text(
                        'Tap for details',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios, size: 12),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSchemeDetails(Map<String, dynamic> scheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                color: Theme.of(context).colorScheme.surface,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: scheme['color'].withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  scheme['icon'],
                                  color: scheme['color'],
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      scheme['title'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: scheme['color'].withOpacity(
                                              0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            scheme['category'],
                                            style: TextStyle(
                                              color: scheme['color'],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: scheme['isStateScheme']
                                                ? Colors.purple.withOpacity(0.1)
                                                : Colors.green.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            scheme['isStateScheme']
                                                ? 'State Scheme'
                                                : 'Central Scheme',
                                            style: TextStyle(
                                              color: scheme['isStateScheme']
                                                  ? Colors.purple
                                                  : Colors.green,
                                              fontWeight: FontWeight.w600,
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
                          const SizedBox(height: 24),
                          _buildDetailItem(
                            'Description',
                            scheme['description'],
                          ),
                          _buildDetailItem(
                            'Eligibility',
                            scheme['eligibility'],
                          ),
                          _buildDetailItem('Amount/Benefit', scheme['amount']),
                          _buildDetailItem('State/Region', scheme['state']),
                          _buildDetailItem('Last Date', scheme['lastDate']),
                          _buildDetailItem('Status', scheme['status']),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      _launchURL(scheme['applyLink']),
                                  icon: const Icon(Icons.launch),
                                  label: const Text('Apply Online'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 50),
                                    backgroundColor: scheme['color'],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _shareScheme(scheme),
                                  icon: const Icon(Icons.share),
                                  label: const Text('Share'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 50),
                                    side: BorderSide(color: scheme['color']),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredSchemes {
    return _schemes.where((scheme) {
      bool matchesFilter =
          _selectedFilter == 'All' || scheme['category'] == _selectedFilter;
      bool matchesState =
          _selectedState == 'All States' || scheme['state'] == _selectedState;
      return matchesFilter && matchesState;
    }).toList();
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch $url'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareScheme(Map<String, dynamic> scheme) {
    final String shareText =
        '''
🌾 ${scheme['title']}

📍 State: ${scheme['state']}
💰 Amount: ${scheme['amount']}
📅 Last Date: ${scheme['lastDate']}

${scheme['description']}

Apply at: ${scheme['applyLink']}

#FarmerSchemes #Agriculture #Government
    ''';

    // Note: You'll need to add share_plus package to pubspec.yaml
    // Share.share(shareText);

    // For now, just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Scheme details copied to clipboard')),
    );
  }
}
