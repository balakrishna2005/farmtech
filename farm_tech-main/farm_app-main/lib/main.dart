import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:farm_app/gen_l10n/app_localizations.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

// Import Firebase configuration
import 'firebase_options.dart';

// Import providers
import 'providers/locale_provider.dart';

// Import screens
import 'screens/welcome_page.dart';
import 'screens/login_page.dart';
import 'screens/signup_page.dart';
import 'screens/home_page.dart';
import 'screens/govt_schemns.dart';
import 'screens/data_visualization.dart';
import 'screens/modern_agricultural_techinques_page.dart';
import 'screens/live_market.dart';
import 'screens/soil_test_page.dart';
import 'screens/crop_recommendation.dart';
import 'screens/profile_page.dart';

// MAIN ENTRY POINT
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Load environment variables from assets
    await dotenv.load(fileName: "assets/.env");

    // Verify API key is present
    if (dotenv.env['GEMINI_API_KEY'] == null ||
        dotenv.env['GEMINI_API_KEY']!.isEmpty) {
      throw Exception('GEMINI_API_KEY not found in environment variables');
    }

    // Initialize Firebase
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyCTLo_qWuwdWGhyeQj0TYAL-LxNKGJ5L6I",
          authDomain: "farmtech3-b0998.firebaseapp.com",
          projectId: "farmtech3-b0998",
          storageBucket: "farmtech3-b0998.firebasestorage.app",
          messagingSenderId: "661520447366",
          appId: "1:661520447366:web:8be6782fd7ed1dbc6dde07",
        ),
      );
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    // Run app with providers
    runApp(
      ChangeNotifierProvider(
        create: (context) => LocaleProvider(),
        child: const FarmTechApp(),
      ),
    );
  } catch (error) {
    print('Firebase initialization failed: $error');
    // Run app without Firebase but still with LocaleProvider
    runApp(
      ChangeNotifierProvider(
        create: (context) => LocaleProvider(),
        child: const FarmTechApp(),
      ),
    );
  }
}

// Firebase AuthGate - checks Firebase authentication state
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // User is signed in
        if (snapshot.hasData && snapshot.data != null) {
          return const HomePage();
        }

        // User is not signed in
        return const WelcomePage();
      },
    );
  }
}

// MAIN APP WIDGET
class FarmTechApp extends StatelessWidget {
  const FarmTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        return MaterialApp(
          title: 'FarmTech - Smart Agriculture',
          debugShowCheckedModeBanner: false,
          // Localization configuration
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''), // English
            Locale('te', ''), // Telugu
          ],
          locale: localeProvider.locale,

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.black87,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 2,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            cardTheme: CardThemeData(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              shadowColor: Colors.black.withOpacity(0.1),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.green, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            textTheme: const TextTheme(
              headlineLarge: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              headlineMedium: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              headlineSmall: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              bodyLarge: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.5,
              ),
              bodyMedium: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.4,
              ),
              bodySmall: TextStyle(fontSize: 12, color: Colors.black45),
            ),
            splashColor: Colors.green.withOpacity(0.1),
            highlightColor: Colors.green.withOpacity(0.05),
          ),
          // Use Firebase AuthGate as the main entry point
          home: const AuthGate(),
          // Define all routes
          routes: {
            '/welcome': (context) => const WelcomePage(),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const SignupPage(),
            '/home': (context) => const HomePage(),
            '/techniques': (context) => const TechniquesPage(),
            '/soil-test': (context) => const SoilTestPage(),
            '/crop-recommendations': (context) =>
                const CropRecommendationsPage(),
            '/market-prices': (context) => const LiveMarketPricesPage(),
            '/schemes': (context) => const GovernmentSchemesPage(),
            '/government-schemes': (context) => const GovernmentSchemesPage(),
            '/visualizations': (context) =>
                const EnhancedDataVisualizationsPage(),
            '/data-visualizations': (context) =>
                const EnhancedDataVisualizationsPage(),
            '/profile': (context) => const ProfilePage(),
            '/settings': (context) => const SettingsPage(),
          },
          // Handle unknown routes
          onUnknownRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => const NotFoundPage(),
            );
          },
        );
      },
    );
  }
}

// PROFILE PAGE
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isEditing = false;
  bool _isLoading = false;
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _stateController;
  late TextEditingController _farmTypeController;
  late TextEditingController _landController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadUserProfile();
  }

  void _initializeControllers() {
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _stateController = TextEditingController();
    _farmTypeController = TextEditingController();
    _landController = TextEditingController();
  }

  void _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final profile = await FirebaseUserProfileManager.instance
            .getCurrentUserProfile();
        if (profile != null) {
          _updateControllers(profile);
        } else {
          // Set default values from Firebase Auth
          _emailController.text = user.email ?? '';
          if (user.displayName != null) {
            final names = user.displayName!.split(' ');
            _firstNameController.text = names.isNotEmpty ? names[0] : '';
            _lastNameController.text = names.length > 1
                ? names.sublist(1).join(' ')
                : '';
          }
        }
      }
    } catch (e) {
      AppUtils.showErrorSnackBar(
        context,
        'Error loading profile: ${e.toString()}',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateControllers(UserProfile profile) {
    _firstNameController.text = profile.firstName;
    _lastNameController.text = profile.lastName;
    _emailController.text = profile.email;
    _phoneController.text = profile.phone;
    _stateController.text = profile.state;
    _farmTypeController.text = profile.farmType;
    _landController.text = profile.land;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _stateController.dispose();
    _farmTypeController.dispose();
    _landController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            IconButton(
              icon: Icon(_isEditing ? Icons.save : Icons.edit),
              onPressed: _isEditing ? _saveProfile : _toggleEdit,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Enhanced Profile Header
                    _buildProfileHeader(),
                    const SizedBox(height: 24),

                    // Personal Information Card
                    _buildPersonalInfoCard(),
                    const SizedBox(height: 24),

                    // Farm Statistics Card
                    _buildFarmStatsCard(),
                    const SizedBox(height: 24),

                    // Logout Button
                    _buildLogoutButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    final user = FirebaseAuth.instance.currentUser;

    // ✅ Safely build the display name
    String displayName =
        (user?.displayName ??
                '${_firstNameController.text} ${_lastNameController.text}')
            .trim();
    if (displayName.isEmpty) {
      displayName = "Unknown User"; // fallback if no name is available
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade600, Colors.green.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green.shade100,
              child: Text(
                AppUtils.getInitials(displayName), // ✅ Now always safe
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            (user?.email ?? _emailController.text).trim().isEmpty
                ? "No email"
                : (user?.email ?? _emailController.text),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _farmTypeController.text.isEmpty
                  ? 'Mixed Farming'
                  : _farmTypeController.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.green.shade600),
                const SizedBox(width: 8),
                Text(
                  'Personal Information',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTextFormField(
              controller: _firstNameController,
              label: 'First Name',
              icon: Icons.person,
              validator: (value) =>
                  AppUtils.validateRequired(value, 'First Name'),
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _lastNameController,
              label: 'Last Name',
              icon: Icons.person,
              validator: (value) =>
                  AppUtils.validateRequired(value, 'Last Name'),
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _emailController,
              label: 'Email',
              icon: Icons.email,
              enabled: false, // Email cannot be changed
              validator: _isEditing ? AppUtils.validateEmail : null,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _phoneController,
              label: 'Phone Number',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: _isEditing ? AppUtils.validatePhone : null,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _stateController,
              label: 'State',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _farmTypeController,
              label: 'Crops Grown',
              icon: Icons.agriculture,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: _landController,
              label: 'Land Size (Acres)',
              icon: Icons.landscape,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing && enabled,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: _isEditing ? null : InputBorder.none,
        filled: true,
        fillColor: _isEditing ? null : Colors.grey.shade50,
      ),
    );
  }

  Widget _buildFarmStatsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.green.shade600),
                const SizedBox(width: 8),
                Text(
                  'Farm Statistics',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Land Size',
                  '${_landController.text.isEmpty ? "0" : _landController.text} Acres',
                  Icons.landscape,
                ),
                _buildStatItem(
                  'Crops',
                  _farmTypeController.text.isEmpty
                      ? 'Mixed'
                      : _farmTypeController.text,
                  Icons.agriculture,
                ),
                _buildStatItem('Experience', '5+ Years', Icons.timeline),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.green.shade600, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedProfile = UserProfile(
        name:
            '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        farmType: _farmTypeController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        state: _stateController.text.trim(),
        land: _landController.text.trim(),
        crops: _farmTypeController.text
            .trim()
            .split(',')
            .map((e) => e.trim())
            .toList(),
      );

      await FirebaseUserProfileManager.instance.updateUserProfile(
        updatedProfile,
      );

      setState(() {
        _isEditing = false;
      });

      AppUtils.showSuccessSnackBar(context, 'Profile updated successfully');
    } catch (e) {
      AppUtils.showErrorSnackBar(
        context,
        'Error updating profile: ${e.toString()}',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showLogoutDialog(BuildContext context) {
    AppUtils.showConfirmationDialog(
      context,
      title: 'Logout',
      content: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      onConfirm: () => FirebaseNavigationHelper.logout(context),
    );
  }
}

// SETTINGS PAGE
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Info Card
          _buildUserInfoCard(),
          const SizedBox(height: 16),

          // Language Section
          _buildSectionHeader('Language'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Language'),
              subtitle: Text(localeProvider.isEnglish ? 'English' : 'తెలుగు'),
              trailing: Switch(
                value: !localeProvider.isEnglish,
                onChanged: (value) {
                  localeProvider.toggleLanguage();
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Notifications Section
          _buildSectionHeader('Notifications'),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications),
              title: const Text('Push Notifications'),
              subtitle: const Text('Get notified about important updates'),
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
          ),
          const SizedBox(height: 16),

          // Appearance Section
          _buildSectionHeader('Appearance'),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              subtitle: const Text('Switch between light and dark themes'),
              value: _darkModeEnabled,
              onChanged: (value) {
                setState(() {
                  _darkModeEnabled = value;
                });
              },
            ),
          ),
          const SizedBox(height: 16),

          // Support Section
          _buildSectionHeader('Support'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              subtitle: const Text('Get help with using the app'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Navigate to help page
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text('Send Feedback'),
              subtitle: const Text('Share your thoughts and suggestions'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Open feedback form
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.star_rate),
              title: const Text('Rate App'),
              subtitle: const Text('Rate us on the app store'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Open app store rating
              },
            ),
          ),
          const SizedBox(height: 16),

          // About Section
          _buildSectionHeader('About'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About FarmTech'),
              subtitle: Text('Version ${AppConstants.version}'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                _showAboutDialog(context);
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacy Policy'),
              subtitle: const Text('Read our privacy policy'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Open privacy policy
              },
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Terms of Service'),
              subtitle: const Text('Read our terms of service'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Open terms of service
              },
            ),
          ),
          const SizedBox(height: 24),

          // Account Management
          _buildSectionHeader('Account'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                'Delete Account',
                style: TextStyle(color: Colors.red),
              ),
              subtitle: const Text('Permanently delete your account'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showDeleteAccountDialog(context),
            ),
          ),
          const SizedBox(height: 16),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoCard() {
    final user = FirebaseAuth.instance.currentUser;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.green.shade100,
              child: Text(
                AppUtils.getInitials(
                  user?.displayName ?? user?.email ?? 'User',
                ),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade600,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'No email',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.green.shade600,
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About FarmTech'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: ${AppConstants.version}'),
            const SizedBox(height: 8),
            const Text(
              'FarmTech is a comprehensive agricultural management platform designed to help farmers optimize their farming practices with modern technology.',
            ),
            const SizedBox(height: 8),
            const Text('Features include:'),
            const SizedBox(height: 4),
            const Text('• Crop recommendations'),
            const Text('• Soil testing'),
            const Text('• Market price tracking'),
            const Text('• Government schemes'),
            const Text('• Data visualizations'),
            const Text('• Modern farming techniques'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    AppUtils.showConfirmationDialog(
      context,
      title: 'Logout',
      content: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      onConfirm: () => FirebaseNavigationHelper.logout(context),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    AppUtils.showConfirmationDialog(
      context,
      title: 'Delete Account',
      content:
          'Are you sure you want to permanently delete your account? This action cannot be undone.',
      confirmText: 'Delete',
      onConfirm: () => _deleteAccount(context),
    );
  }

  void _deleteAccount(BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Delete user profile from Firestore
        await FirebaseUserProfileManager.instance.deleteUserProfile();

        // Delete Firebase Auth account
        await user.delete();

        // Navigate to welcome page
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/welcome',
          (route) => false,
        );
      }
    } catch (e) {
      AppUtils.showErrorSnackBar(
        context,
        'Error deleting account: ${e.toString()}',
      );
    }
  }
}

// NOT FOUND PAGE
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page Not Found'),
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 100, color: Colors.grey.shade400),
            const SizedBox(height: 24),
            Text(
              '404',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Page Not Found',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              ),
              icon: const Icon(Icons.home),
              label: const Text('Go Home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// UTILITY CLASSES AND HELPER FUNCTIONS
class AppUtils {
  static String getInitials(String name) {
    if (name.trim().isEmpty) return 'U'; // handle spaces

    final parts = name.trim().split(RegExp(r'\s+')); // split on multiple spaces
    if (parts.isEmpty || parts[0].isEmpty) return 'U';

    if (parts.length == 1 || parts[1].isEmpty) {
      return parts[0][0].toUpperCase();
    }

    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]+');
    if (!phoneRegex.hasMatch(value.trim()) || value.trim().length < 10) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static void showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmText,
    required VoidCallback onConfirm,
    String cancelText = 'Cancel',
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text(
              confirmText,
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );
  }
}

// FIREBASE USER PROFILE MANAGER
class FirebaseUserProfileManager {
  static final FirebaseUserProfileManager _instance =
      FirebaseUserProfileManager._internal();
  factory FirebaseUserProfileManager() => _instance;
  FirebaseUserProfileManager._internal();

  static FirebaseUserProfileManager get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserProfile?> getCurrentUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserProfile.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(profile.toMap(), SetOptions(merge: true));

      // Update Firebase Auth display name
      await user.updateDisplayName(profile.name);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  Future<void> deleteUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No authenticated user');

      await _firestore.collection('users').doc(user.uid).delete();
    } catch (e) {
      print('Error deleting user profile: $e');
      rethrow;
    }
  }
}

// USER PROFILE MODEL
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String farmType;
  final String firstName;
  final String lastName;
  final String state;
  final String land;
  final List<String> crops;

  UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.farmType,
    required this.firstName,
    required this.lastName,
    required this.state,
    required this.land,
    required this.crops,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      farmType: map['farmType'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      state: map['state'] ?? '',
      land: map['land'] ?? '',
      crops: List<String>.from(map['crops'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'farmType': farmType,
      'firstName': firstName,
      'lastName': lastName,
      'state': state,
      'land': land,
      'crops': crops,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

// FIREBASE NAVIGATION HELPER
class FirebaseNavigationHelper {
  static Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
    } catch (e) {
      AppUtils.showErrorSnackBar(context, 'Error logging out: ${e.toString()}');
    }
  }
}

// APP CONSTANTS
class AppConstants {
  static const String version = '1.0.0';
  static const String appName = 'FarmTech';
  static const String appDescription = 'Smart Agriculture Management Platform';

  // Firebase Collection Names
  static const String usersCollection = 'users';
  static const String cropsCollection = 'crops';
  static const String soilTestsCollection = 'soil_tests';
  static const String marketPricesCollection = 'market_prices';
  static const String governmentSchemesCollection = 'government_schemes';

  // Supported Languages
  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('te', ''), // Telugu
  ];

  // Default Values
  static const String defaultFarmType = 'Mixed Farming';
  static const String defaultLandSize = '5';
  static const String defaultState = 'Andhra Pradesh';
}
