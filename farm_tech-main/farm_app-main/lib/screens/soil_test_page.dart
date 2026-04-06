import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fl_chart/fl_chart.dart';

class SoilTestPage extends StatefulWidget {
  const SoilTestPage({super.key});

  @override
  State<SoilTestPage> createState() => _SoilTestPageState();
}

class _SoilTestPageState extends State<SoilTestPage>
    with TickerProviderStateMixin {
  bool _hasReport = false;
  bool _isUploading = false;
  bool _isAnalyzing = false;
  bool _isLoadingReports = false;
  double _uploadProgress = 0.0;
  Map<String, dynamic>? _currentAnalysis;
  dynamic _selectedFile;
  String? _selectedFileName;
  Uint8List? _selectedFileBytes;
  final ImagePicker _imagePicker = ImagePicker();

  // Processing status messages
  String _currentProcessingMessage = '';

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Updated Gemini AI Configuration
  static const String _geminiApiKey = 'AIzaSyBv9nt44mVSZ_rjSKnMyUmBs3KV1Sy0jCo';
  static const String _geminiApiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_geminiApiKey';

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  List<Map<String, dynamic>> _userReports = [];
  User? _currentUser;

  // Crop images mapping
  final Map<String, String> _cropImages = {
    'rice':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400',
    'wheat':
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400',
    'corn': 'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=400',
    'tomato':
        'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400',
    'potato':
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400',
    'soybean':
        'https://images.unsplash.com/photo-1518835814650-e5c8a9fca75c?w=400',
    'cotton':
        'https://images.unsplash.com/photo-1517849845537-4d257902454a?w=400',
    'sugarcane':
        'https://images.unsplash.com/photo-1545389336-cf090694435e?w=400',
    'onion':
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400',
    'carrot':
        'https://images.unsplash.com/photo-1445282768818-728615cc910a?w=400',
    'cabbage':
        'https://images.unsplash.com/photo-1594282589890-7bbe74885d78?w=400',
    'lettuce':
        'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400',
  };

  @override
  void initState() {
    super.initState();
    _currentUser = _auth.currentUser;
    _setupAnimations();
    _loadUserReports();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  // Firebase Methods
  Future<void> _loadUserReports() async {
    if (_currentUser == null) return;

    setState(() {
      _isLoadingReports = true;
    });

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('soil_reports')
          .orderBy('date', descending: true)
          .get();

      final reports = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'date': (data['date'] as Timestamp).toDate(),
          'location': data['location'] ?? 'Unknown Location',
          'ph': data['ph']?.toDouble() ?? 0.0,
          'nitrogen': data['nitrogen']?.toDouble() ?? 0.0,
          'phosphorus': data['phosphorus']?.toDouble() ?? 0.0,
          'potassium': data['potassium']?.toDouble() ?? 0.0,
          'organic_matter': data['organic_matter']?.toDouble() ?? 0.0,
          'sulfur': data['sulfur']?.toDouble() ?? 0.0,
          'zinc': data['zinc']?.toDouble() ?? 0.0,
          'iron': data['iron']?.toDouble() ?? 0.0,
          'calcium': data['calcium']?.toDouble(),
          'magnesium': data['magnesium']?.toDouble(),
          'status': data['status'] ?? 'Fair',
          'analysis_summary': data['analysis_summary'],
          'recommendations': List<String>.from(data['recommendations'] ?? []),
          'recommended_crops': List<Map<String, dynamic>>.from(
            (data['recommended_crops'] ?? []).map(
              (crop) => Map<String, dynamic>.from(crop),
            ),
          ),
          'deficiencies': List<String>.from(data['deficiencies'] ?? []),
          'excesses': List<String>.from(data['excesses'] ?? []),
          'ai_generated': data['ai_generated'] ?? false,
          'file_url': data['file_url'],
          'gemini_summary': data['gemini_summary'],
        };
      }).toList();

      setState(() {
        _userReports = reports;
        _isLoadingReports = false;
      });
    } catch (e) {
      print('Error loading user reports: $e');
      setState(() {
        _isLoadingReports = false;
      });
      _showErrorSnackBar('Failed to load previous reports');
    }
  }

  UploadTask? _currentUploadTask;

  Future<String?> _uploadFileToStorage(
    Uint8List fileBytes,
    String fileName,
  ) async {
    try {
      print('📤 Starting file upload to Firebase Storage...');
      setState(() {
        _currentProcessingMessage = 'Uploading PDF to secure cloud storage...';
      });

      final String userId = _currentUser!.uid;
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String path = 'soil_reports/$userId/$timestamp-$fileName';

      final Reference ref = _storage.ref().child(path);
      final UploadTask uploadTask = ref.putData(
        fileBytes,
        SettableMetadata(contentType: _getMimeType(fileName)),
      );
      _currentUploadTask = uploadTask;

      // Monitor upload progress
      uploadTask.snapshotEvents.listen(
        (TaskSnapshot snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          if (mounted) {
            setState(() {
              _uploadProgress = progress * 0.3; // First 30% for file upload
            });
          }
        },
        onError: (e) {
          if (e.toString().contains('canceled')) {
            if (mounted) {
              setState(() {
                _isUploading = false;
                _uploadProgress = 0.0;
              });
            }
          } else {
            if (mounted) {
              setState(() {
                _isUploading = false;
              });
            }
            _showErrorSnackBar('Upload failed: $e');
          }
        },
      );

      final TaskSnapshot snapshot = await uploadTask.whenComplete(() {});
      if (snapshot.state != TaskState.success) {
        throw Exception('Upload failed');
      }

      final String downloadUrl = await snapshot.ref.getDownloadURL();
      print('✅ File uploaded successfully to: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Error uploading file: $e');
      _showErrorSnackBar('Failed to upload file: ${e.toString()}');
      return null;
    }
  }

  Future<void> _saveAnalysisToFirebase(
    Map<String, dynamic> analysis,
    String? fileUrl,
  ) async {
    if (_currentUser == null) return;

    try {
      print('💾 Saving analysis report to Firebase Firestore...');
      setState(() {
        _currentProcessingMessage =
            'Saving comprehensive soil analysis report...';
      });

      final analysisData = {
        ...analysis,
        'userId': _currentUser!.uid,
        'file_url': fileUrl,
        'created_at': FieldValue.serverTimestamp(),
        'date': Timestamp.fromDate(analysis['date']),
      };

      analysisData.remove('date');
      analysisData['date'] = Timestamp.fromDate(analysis['date']);

      await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('soil_reports')
          .add(analysisData);

      await _firestore.collection('users').doc(_currentUser!.uid).update({
        'soil_reports_count': FieldValue.increment(1),
        'last_soil_test': FieldValue.serverTimestamp(),
      });

      print('✅ Analysis report saved successfully to Firestore');
      await _loadUserReports();
    } catch (e) {
      print('❌ Error saving analysis to Firebase: $e');
      _showErrorSnackBar('Failed to save analysis');
    }
  }

  // Enhanced Gemini AI Integration
  Future<Map<String, dynamic>?> _analyzeWithGeminiAI(
    Uint8List fileBytes,
    String fileName,
  ) async {
    try {
      print('🤖 Starting Enhanced Gemini AI analysis...');
      setState(() {
        _currentProcessingMessage = 'Requesting Gemini AI for soil analysis...';
        _uploadProgress = 0.4;
      });

      final base64Data = base64Encode(fileBytes);
      final mimeType = _getMimeType(fileName);

      print('📄 File details: ${fileBytes.length} bytes, MIME: $mimeType');

      // Enhanced prompt for comprehensive analysis
      final prompt = """
You are an advanced agricultural AI analyzing a soil test report. Provide a comprehensive analysis with the following structure:

ANALYSIS REQUIREMENTS:
1. Extract all numerical soil parameters (pH, N-P-K, micronutrients)
2. Provide detailed soil health assessment
3. Generate specific crop recommendations with images
4. Create actionable fertilizer recommendations
5. Assess soil deficiencies and excesses

REQUIRED JSON OUTPUT:
{
  "summary": "3-4 sentence executive summary of soil health and key findings",
  "ph": (extract pH value, optimal: 6.0-7.5),
  "nitrogen": (percentage or ppm converted to percentage),
  "phosphorus": (percentage or ppm converted to percentage), 
  "potassium": (percentage or ppm converted to percentage),
  "organic_matter": (percentage),
  "sulfur": (ppm value),
  "zinc": (ppm value, optimal: 0.6-2.0),
  "iron": (ppm value, optimal: 4.5-10),
  "calcium": (ppm value if available),
  "magnesium": (ppm value if available),
  "soil_health_score": (0-100 overall score),
  "status": ("Excellent", "Good", "Fair", or "Poor"),
  "location": "extracted location or 'AI Analyzed Soil Report'",
  "test_date": "YYYY-MM-DD format if found",
  "analysis_summary": "Detailed 5-point bullet analysis of soil condition",
  "recommendations": [
    "5-7 specific actionable recommendations for soil improvement",
    "Include fertilizer rates, amendment suggestions, and management practices"
  ],
  "recommended_crops": [
    {
      "name": "Crop Name (e.g., Rice, Wheat, Tomato, Corn, Soybean)",
      "suitability_score": (0-100),
      "description": "Why this crop is suitable based on soil analysis",
      "growing_season": "Optimal planting/growing period",
      "expected_yield": "Yield expectations based on soil conditions",
      "image_key": "crop name in lowercase for image mapping"
    }
  ],
  "deficiencies": ["List of nutrient deficiencies identified"],
  "excesses": ["List of nutrient excesses identified"],
  "fertilizer_recommendations": {
    "primary": "N-P-K recommendations with rates",
    "secondary": "Ca, Mg, S recommendations if needed",
    "micronutrients": "Fe, Zn, Mn recommendations if needed",
    "organic": "Compost/organic matter suggestions"
  }
}

IMPORTANT: Return ONLY valid JSON without any markdown formatting or explanation text.
""";

      final requestBody = {
        "contents": [
          {
            "parts": [
              {"text": prompt},
              {
                "inline_data": {"mime_type": mimeType, "data": base64Data},
              },
            ],
          },
        ],
        "generationConfig": {
          "temperature": 0.2,
          "topK": 40,
          "topP": 0.95,
          "maxOutputTokens": 4096,
        },
        "safetySettings": [
          {
            "category": "HARM_CATEGORY_HARASSMENT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE",
          },
          {
            "category": "HARM_CATEGORY_HATE_SPEECH",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE",
          },
          {
            "category": "HARM_CATEGORY_SEXUALLY_EXPLICIT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE",
          },
          {
            "category": "HARM_CATEGORY_DANGEROUS_CONTENT",
            "threshold": "BLOCK_MEDIUM_AND_ABOVE",
          },
        ],
      };

      setState(() {
        _currentProcessingMessage =
            'Gemini AI analyzing soil composition and nutrients...';
        _uploadProgress = 0.6;
      });

      print('🚀 Sending request to Gemini AI API...');

      final response = await http
          .post(
            Uri.parse(_geminiApiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(
            const Duration(seconds: 60),
            onTimeout: () {
              throw Exception(
                'Request timeout - Gemini AI took too long to respond',
              );
            },
          );

      setState(() {
        _currentProcessingMessage =
            'Processing AI analysis and generating visualizations...';
        _uploadProgress = 0.8;
      });

      print('📊 Gemini API Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['candidates'] == null ||
            responseData['candidates'].isEmpty) {
          print('❌ No candidates in Gemini response');
          throw Exception('No analysis candidates returned from Gemini AI');
        }

        final candidate = responseData['candidates'][0];
        final generatedText = candidate['content']['parts'][0]['text'];

        print('✅ Gemini AI analysis completed successfully');
        print(
          '📝 Generated response preview: ${generatedText.substring(0, math.min(200, generatedText.length))}...',
        );

        // Clean and parse JSON
        String cleanedText = generatedText.trim();
        if (cleanedText.startsWith('```json')) {
          cleanedText = cleanedText.substring(7);
        }
        if (cleanedText.startsWith('```')) {
          cleanedText = cleanedText.substring(3);
        }
        if (cleanedText.endsWith('```')) {
          cleanedText = cleanedText.substring(0, cleanedText.length - 3);
        }
        cleanedText = cleanedText.trim();

        try {
          final aiAnalysis = jsonDecode(cleanedText);
          print('✅ Successfully parsed Gemini AI JSON response');

          setState(() {
            _currentProcessingMessage =
                'Generating crop recommendations and visualizations...';
            _uploadProgress = 0.9;
          });

          return _convertAIAnalysisToAppFormat(aiAnalysis);
        } catch (jsonError) {
          print('❌ JSON parsing error: $jsonError');

          // Try to extract JSON from text
          final jsonMatch = RegExp(
            r'\{.*\}',
            dotAll: true,
          ).firstMatch(cleanedText);
          if (jsonMatch != null) {
            try {
              final extractedJson = jsonMatch.group(0)!;
              final aiAnalysis = jsonDecode(extractedJson);
              print('✅ Successfully extracted and parsed JSON from response');
              return _convertAIAnalysisToAppFormat(aiAnalysis);
            } catch (e) {
              print('❌ Failed to parse extracted JSON: $e');
            }
          }

          throw Exception('Failed to parse Gemini AI response as JSON');
        }
      } else {
        print('❌ Gemini API Error: ${response.statusCode}');
        print('Error response: ${response.body}');

        try {
          final errorData = jsonDecode(response.body);
          final errorMessage =
              errorData['error']?['message'] ?? 'Unknown API error';
          throw Exception('Gemini AI API Error: $errorMessage');
        } catch (e) {
          throw Exception(
            'Gemini AI API Error (${response.statusCode}): ${response.body}',
          );
        }
      }
    } catch (e) {
      print('❌ Error in Gemini AI analysis: $e');

      if (mounted) {
        String userMessage = 'AI analysis failed';
        if (e.toString().contains('timeout')) {
          userMessage =
              'Analysis timed out. Please try again with a clearer image.';
        } else if (e.toString().contains('API Error')) {
          userMessage =
              'AI service temporarily unavailable. Please try again later.';
        } else if (e.toString().contains('JSON')) {
          userMessage =
              'Analysis completed but data format was invalid. Using enhanced sample data.';
        }
        _showErrorSnackBar(userMessage);
      }

      return null;
    }
  }

  Map<String, dynamic> _convertAIAnalysisToAppFormat(
    Map<String, dynamic> aiAnalysis,
  ) {
    print('🔄 Converting Gemini AI analysis to app format...');

    // Enhanced crop recommendations with proper image URLs
    final suitableCrops = List<Map<String, dynamic>>.from(
      (aiAnalysis['recommended_crops'] ??
              _generateDefaultCropsFromSoil(aiAnalysis))
          .map((crop) {
            final cropName = crop['name'] ?? 'Unknown Crop';
            final imageKey =
                crop['image_key'] ?? cropName.toLowerCase().replaceAll(' ', '');

            return {
              'name': cropName,
              'description':
                  crop['description'] ?? 'Suitable for current soil conditions',
              'image_url': _cropImages[imageKey] ?? _cropImages['rice'] ?? '',
              'suitability':
                  (crop['suitability_score'] ?? crop['suitability'] ?? 70)
                      .toInt(),
              'growing_season': crop['growing_season'] ?? 'Season-appropriate',
              'expected_yield':
                  crop['expected_yield'] ?? 'Good yield potential',
            };
          }),
    );

    // Enhanced recommendations
    final recommendations = List<String>.from(
      aiAnalysis['recommendations'] ??
          _generateSmartRecommendations(aiAnalysis),
    );

    String location =
        aiAnalysis['location'] ?? 'AI Enhanced Soil Analysis Report';
    DateTime analysisDate = DateTime.now();

    if (aiAnalysis['test_date'] != null) {
      try {
        analysisDate = DateTime.parse(aiAnalysis['test_date']);
      } catch (e) {
        print('Could not parse date: ${aiAnalysis['test_date']}');
      }
    }

    final analysis = {
      'date': analysisDate,
      'location': location,
      'ph': _parseDouble(aiAnalysis['ph'], 6.5),
      'nitrogen': _parseDouble(aiAnalysis['nitrogen'], 0.25),
      'phosphorus': _parseDouble(aiAnalysis['phosphorus'], 0.20),
      'potassium': _parseDouble(aiAnalysis['potassium'], 0.15),
      'organic_matter': _parseDouble(aiAnalysis['organic_matter'], 3.0),
      'sulfur': _parseDouble(aiAnalysis['sulfur'], 15.0),
      'zinc': _parseDouble(aiAnalysis['zinc'], 1.0),
      'iron': _parseDouble(aiAnalysis['iron'], 4.0),
      'calcium': _parseDouble(aiAnalysis['calcium'], null),
      'magnesium': _parseDouble(aiAnalysis['magnesium'], null),
      'status': aiAnalysis['status'] ?? _calculateSoilStatus(aiAnalysis),
      'analysis_summary':
          aiAnalysis['analysis_summary'] ??
          aiAnalysis['summary'] ??
          'Comprehensive AI analysis completed',
      'recommendations': recommendations,
      'recommended_crops': suitableCrops,
      'deficiencies': List<String>.from(aiAnalysis['deficiencies'] ?? []),
      'excesses': List<String>.from(aiAnalysis['excesses'] ?? []),
      'soil_health_score': _parseDouble(
        aiAnalysis['soil_health_score'],
        75.0,
      )?.toInt(),
      'ai_generated': true,
      'gemini_summary': aiAnalysis['summary'],
      'fertilizer_recommendations': aiAnalysis['fertilizer_recommendations'],
    };

    print('✅ Successfully converted AI analysis to app format');
    return analysis;
  }

  // Helper methods
  double _parseDouble(dynamic value, double? defaultValue) {
    if (value == null) return defaultValue ?? 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return defaultValue ?? 0.0;
      }
    }
    return defaultValue ?? 0.0;
  }

  String _calculateSoilStatus(Map<String, dynamic> analysis) {
    final ph = _parseDouble(analysis['ph'], 6.5);
    final nitrogen = _parseDouble(analysis['nitrogen'], 0.25);
    final phosphorus = _parseDouble(analysis['phosphorus'], 0.20);
    final organicMatter = _parseDouble(analysis['organic_matter'], 3.0);

    int score = 0;
    if (ph >= 6.0 && ph <= 7.5)
      score += 25;
    else if (ph >= 5.5 && ph <= 8.0)
      score += 15;

    if (nitrogen >= 0.3)
      score += 25;
    else if (nitrogen >= 0.2)
      score += 15;

    if (phosphorus >= 0.25)
      score += 25;
    else if (phosphorus >= 0.15)
      score += 15;

    if (organicMatter >= 3.0)
      score += 25;
    else if (organicMatter >= 2.0)
      score += 15;

    if (score >= 85) return 'Excellent';
    if (score >= 65) return 'Good';
    if (score >= 45) return 'Fair';
    return 'Poor';
  }

  List<Map<String, dynamic>> _generateDefaultCropsFromSoil(
    Map<String, dynamic> analysis,
  ) {
    final ph = _parseDouble(analysis['ph'], 6.5);

    List<Map<String, dynamic>> defaultCrops = [
      {
        'name': 'Rice',
        'suitability_score': ph >= 5.5 && ph <= 7.0 ? 90 : 70,
        'description': 'Well-suited for current soil conditions',
        'growing_season': 'Monsoon season',
        'expected_yield': 'Good yield potential',
        'image_key': 'rice',
      },
      {
        'name': 'Wheat',
        'suitability_score': ph >= 6.0 && ph <= 7.5 ? 85 : 65,
        'description': 'Excellent choice for current pH levels',
        'growing_season': 'Winter season',
        'expected_yield': 'High yield expected',
        'image_key': 'wheat',
      },
      {
        'name': 'Corn',
        'suitability_score': ph >= 6.0 && ph <= 7.0 ? 80 : 60,
        'description': 'Good fit for soil nutrient profile',
        'growing_season': 'Summer season',
        'expected_yield': 'Moderate to high yield',
        'image_key': 'corn',
      },
      {
        'name': 'Tomato',
        'suitability_score': ph >= 6.0 && ph <= 7.0 ? 85 : 65,
        'description': 'Suitable for current soil conditions',
        'growing_season': 'Spring to fall',
        'expected_yield': 'Good fruit production',
        'image_key': 'tomato',
      },
    ];

    return defaultCrops;
  }

  List<String> _generateSmartRecommendations(Map<String, dynamic> analysis) {
    List<String> recommendations = [
      'Conduct regular soil testing every 6 months to monitor nutrient changes',
      'Apply organic compost to improve soil structure and water retention',
      'Consider drip irrigation to optimize water usage and prevent nutrient leaching',
      'Rotate crops seasonally to maintain soil health and prevent pest buildup',
      'Monitor pH levels and adjust with lime or sulfur as needed',
    ];

    final ph = _parseDouble(analysis['ph'], 6.5);
    if (ph < 6.0) {
      recommendations.insert(
        0,
        'Apply agricultural lime at 500-1000 lbs per acre to raise pH',
      );
    } else if (ph > 7.5) {
      recommendations.insert(
        0,
        'Add elemental sulfur at 300-500 lbs per acre to lower pH',
      );
    }

    return recommendations;
  }

  String _getMimeType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/pdf';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final isMobile = size.width < 480;

    if (_currentUser == null) {
      return _buildAuthRequiredView(context);
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        title: Text(
          'Enhanced AI Soil Analysis',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            fontSize: isMobile ? 18 : 22,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.help_outline_rounded),
              onPressed: _showHelpDialog,
              tooltip: 'Help',
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(
              isMobile
                  ? 12
                  : isTablet
                  ? 24
                  : 16,
            ),
            child: Column(
              children: [
                _buildModernHeader(context, isMobile, isTablet),
                SizedBox(height: isMobile ? 16 : 24),
                _buildEnhancedUploadSection(context, isMobile, isTablet),
                if (_isUploading) _buildModernUploadProgress(context, isMobile),
                if (_isAnalyzing)
                  _buildModernAnalyzingIndicator(context, isMobile),
                if (_hasReport && _currentAnalysis != null) ...[
                  SizedBox(height: isMobile ? 16 : 24),
                  _buildAnalysisResultCard(
                    context,
                    _currentAnalysis!,
                    isMobile,
                    isTablet,
                  ),
                  const SizedBox(height: 16),
                  _buildDataVisualizationCard(
                    context,
                    _currentAnalysis!,
                    isMobile,
                    isTablet,
                  ),
                  const SizedBox(height: 16),
                  _buildNutrientsCard(
                    context,
                    _currentAnalysis!,
                    isMobile,
                    isTablet,
                  ),
                  const SizedBox(height: 16),
                  _buildRecommendationsCard(
                    context,
                    _currentAnalysis!,
                    isMobile,
                    isTablet,
                  ),
                  const SizedBox(height: 16),
                  _buildCropRecommendationsCard(
                    context,
                    _currentAnalysis!,
                    isMobile,
                    isTablet,
                  ),
                ],
                SizedBox(height: isMobile ? 16 : 24),
                _buildUserReportsSection(context, isMobile, isTablet),
                SizedBox(height: isMobile ? 20 : 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthRequiredView(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.account_circle_rounded,
                size: 80,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
              ),
              const SizedBox(height: 24),
              Text(
                'Login Required',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please log in to access enhanced AI soil analysis features.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed('/login');
                },
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernHeader(
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      padding: EdgeInsets.all(
        isMobile
            ? 20
            : isTablet
            ? 32
            : 24,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
            Theme.of(context).colorScheme.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enhanced Gemini AI Soil Analysis',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 20 : 24,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: isMobile ? 8 : 12),
                Text(
                  'Upload your soil test PDF for comprehensive AI analysis with detailed visualizations, smart crop recommendations, and expert farming insights.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: isMobile ? 14 : 16,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: isMobile ? 12 : 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFeatureChip('🤖 Gemini AI Powered', Colors.white),
                    _buildFeatureChip('📊 Data Visualization', Colors.white),
                    _buildFeatureChip(
                      '🌱 Smart Crop Suggestions',
                      Colors.white,
                    ),
                    _buildFeatureChip('☁️ Cloud Storage', Colors.white),
                  ],
                ),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureChip(String label, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEnhancedUploadSection(
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 16
              : isTablet
              ? 28
              : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.upload_file_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Upload Soil Test Report (PDF)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 18 : 22,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 16 : 20),

            // Enhanced file upload area
            GestureDetector(
              onTap: _isUploading || _isAnalyzing ? null : _pickFile,
              child: Container(
                height: isMobile ? 180 : 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedFile != null
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).dividerColor,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
                  color: _selectedFile != null
                      ? Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withOpacity(0.3)
                      : Theme.of(
                          context,
                        ).colorScheme.surfaceVariant.withOpacity(0.5),
                ),
                child: _selectedFile != null || _selectedFileName != null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            size: isMobile ? 48 : 56,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(height: isMobile ? 12 : 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              _selectedFileName ?? 'PDF file selected',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isMobile ? 14 : 16,
                                  ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(height: isMobile ? 16 : 20),
                          ElevatedButton.icon(
                            onPressed: _isUploading || _isAnalyzing
                                ? null
                                : _processSelectedFile,
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 20,
                            ),
                            label: Text(
                              'Analyze with Enhanced Gemini AI',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isMobile ? 14 : 15,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 20 : 24,
                                vertical: isMobile ? 12 : 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_rounded,
                            size: isMobile ? 56 : 72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(height: isMobile ? 16 : 20),
                          Text(
                            'Upload Soil Test PDF Report',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: isMobile ? 18 : 20,
                                ),
                          ),
                          SizedBox(height: isMobile ? 8 : 12),
                          Text(
                            'Supports: PDF files only\nMax size: 10MB',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontSize: isMobile ? 13 : 14,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: isMobile ? 12 : 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 18,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Enhanced Gemini AI Analysis',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: isMobile ? 14 : 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
            SizedBox(height: isMobile ? 16 : 20),

            // Upload button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isUploading || _isAnalyzing ? null : _pickFile,
                icon: const Icon(Icons.folder_open_rounded),
                label: const Text('Choose PDF File'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernUploadProgress(BuildContext context, bool isMobile) {
    return Container(
      margin: EdgeInsets.only(top: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.cloud_upload_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentProcessingMessage.isNotEmpty
                            ? _currentProcessingMessage
                            : 'Uploading PDF to secure cloud storage...',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 14 : 16,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(_uploadProgress * 100).toStringAsFixed(0)}% complete',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _cancelUpload,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.withOpacity(0.1),
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _uploadProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: Theme.of(
                context,
              ).colorScheme.outline.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernAnalyzingIndicator(BuildContext context, bool isMobile) {
    return Container(
      margin: EdgeInsets.only(top: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentProcessingMessage.isNotEmpty
                            ? _currentProcessingMessage
                            : 'Enhanced Gemini AI analyzing your soil test...',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 14 : 16,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Processing nutrient data and generating smart recommendations',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: isMobile ? 12 : 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: Colors.blue.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ],
        ),
      ),
    );
  }

  // Cross-platform file picker - PDF only
  Future<void> _pickFile() async {
    try {
      print('📁 Opening file picker for PDF selection...');

      if (kIsWeb) {
        final html.FileUploadInputElement uploadInput =
            html.FileUploadInputElement();
        uploadInput.accept = '.pdf,application/pdf';
        uploadInput.click();

        uploadInput.onChange.listen((event) {
          final files = uploadInput.files;
          if (files!.isNotEmpty) {
            final file = files.first;

            print('📄 Selected file: ${file.name} (${file.size} bytes)');

            if (file.size > 10 * 1024 * 1024) {
              _showErrorSnackBar('PDF file too large. Maximum size is 10MB.');
              return;
            }

            if (!file.name.toLowerCase().endsWith('.pdf')) {
              _showErrorSnackBar('Please select a PDF file only.');
              return;
            }

            final reader = html.FileReader();
            reader.onLoadEnd.listen((event) {
              setState(() {
                _selectedFile = file;
                _selectedFileName = file.name;
                _selectedFileBytes = reader.result as Uint8List?;
              });
              print('✅ PDF file loaded successfully');
            });

            reader.readAsArrayBuffer(file);
          }
        });
      } else {
        // For mobile, we'll use image picker but clarify it's for documents
        final XFile? file = await _imagePicker.pickImage(
          source: ImageSource.gallery,
        );

        if (file != null) {
          if (!file.name.toLowerCase().endsWith('.pdf')) {
            _showErrorSnackBar(
              'Please select a PDF file. Use a file manager app to select PDF documents.',
            );
            return;
          }

          final bytes = await file.readAsBytes();

          if (bytes.length > 10 * 1024 * 1024) {
            _showErrorSnackBar('PDF file too large. Maximum size is 10MB.');
            return;
          }

          setState(() {
            _selectedFile = File(file.path);
            _selectedFileName = file.name;
            _selectedFileBytes = bytes;
          });

          print('✅ PDF file selected on mobile: ${file.name}');
        }
      }
    } catch (e) {
      print('❌ Error selecting PDF file: $e');
      _showErrorSnackBar('Error selecting PDF file: ${e.toString()}');
    }
  }

  Future<void> _processSelectedFile() async {
    if (_selectedFileBytes == null && _selectedFile == null) {
      _showErrorSnackBar('No PDF file selected');
      return;
    }

    print('🚀 Starting PDF processing pipeline...');

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _currentProcessingMessage = 'Initializing PDF upload process...';
    });

    Uint8List? fileBytes = _selectedFileBytes;

    if (fileBytes == null && _selectedFile != null && !kIsWeb) {
      try {
        fileBytes = await (_selectedFile as File).readAsBytes();
        print('📖 Successfully read PDF file from mobile storage');
      } catch (e) {
        print('❌ Error reading PDF file: $e');
        _showErrorSnackBar('Error reading PDF file');
        setState(() => _isUploading = false);
        return;
      }
    }

    if (fileBytes == null) {
      _showErrorSnackBar('Unable to read PDF file data');
      setState(() => _isUploading = false);
      return;
    }

    // Upload PDF to Firebase Storage
    String? fileUrl;
    if (_selectedFileName != null) {
      fileUrl = await _uploadFileToStorage(fileBytes, _selectedFileName!);
      if (fileUrl == null) {
        setState(() => _isUploading = false);
        return;
      }
    }

    setState(() {
      _isUploading = false;
      _isAnalyzing = true;
      _currentProcessingMessage = 'Preparing PDF for Gemini AI analysis...';
    });

    // Analyze with Gemini AI
    Map<String, dynamic>? analysis;

    if (_selectedFileName != null) {
      try {
        analysis = await _analyzeWithGeminiAI(fileBytes, _selectedFileName!);
      } catch (e) {
        print('❌ Gemini AI analysis failed: $e');
      }
    }

    // Fallback if AI fails
    if (analysis == null) {
      print('⚠️ Using enhanced sample analysis as fallback');
      setState(() {
        _currentProcessingMessage = 'Generating comprehensive soil analysis...';
      });

      await Future.delayed(const Duration(seconds: 2));
      analysis = _generateEnhancedSampleAnalysis();
      _showErrorSnackBar(
        'AI analysis temporarily unavailable. Generated enhanced sample analysis.',
      );
    }

    if (mounted && analysis != null) {
      setState(() {
        _currentProcessingMessage =
            'Saving analysis report to cloud database...';
      });

      try {
        await _saveAnalysisToFirebase(analysis, fileUrl);
        print('✅ Complete analysis pipeline finished successfully');
      } catch (e) {
        print('❌ Failed to save to Firebase: $e');
        _showErrorSnackBar(
          'Analysis completed but failed to save. Please check connection.',
        );
      }

      setState(() {
        _isAnalyzing = false;
        _hasReport = true;
        _currentAnalysis = analysis;
        _currentProcessingMessage = '';
      });

      _showSuccessSnackBar(
        analysis['ai_generated'] == true
            ? '🤖 Enhanced Gemini AI analysis completed successfully!'
            : '📊 Comprehensive soil analysis completed!',
      );

      // Clear selected file
      setState(() {
        _selectedFile = null;
        _selectedFileName = null;
        _selectedFileBytes = null;
      });
    } else {
      setState(() {
        _isAnalyzing = false;
        _currentProcessingMessage = '';
      });
      _showErrorSnackBar('Analysis failed. Please try again with a clear PDF.');
    }
  }

  Map<String, dynamic> _generateEnhancedSampleAnalysis() {
    final random = DateTime.now().millisecond;
    final ph = 6.2 + (random % 15) / 10.0;
    final nitrogen = 0.20 + (random % 35) / 100.0;
    final phosphorus = 0.15 + (random % 30) / 100.0;
    final potassium = 0.12 + (random % 25) / 100.0;
    final organicMatter = 2.5 + (random % 30) / 10.0;

    return {
      'date': DateTime.now(),
      'location': 'Enhanced Sample Analysis - Comprehensive Demo Data',
      'ph': ph,
      'nitrogen': nitrogen,
      'phosphorus': phosphorus,
      'potassium': potassium,
      'organic_matter': organicMatter,
      'sulfur': 12.0 + (random % 20).toDouble(),
      'zinc': 0.8 + (random % 15) / 10.0,
      'iron': 3.0 + (random % 30) / 10.0,
      'calcium': 1200.0 + (random % 500).toDouble(),
      'magnesium': 180.0 + (random % 120).toDouble(),
      'status': _calculateSoilStatus({
        'ph': ph,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'organic_matter': organicMatter,
      }),
      'analysis_summary':
          'Comprehensive soil analysis reveals balanced nutrient profile with optimal pH levels for most crops. Organic matter content supports good soil structure and water retention.',
      'recommendations': _generateSmartRecommendations({
        'ph': ph,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
        'organic_matter': organicMatter,
      }),
      'recommended_crops': _generateDefaultCropsFromSoil({
        'ph': ph,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
      }),
      'deficiencies': [],
      'excesses': [],
      'soil_health_score': 85,
      'ai_generated': false,
      'gemini_summary':
          'Enhanced sample analysis generated with comprehensive data visualization and smart crop recommendations.',
    };
  }

  // Data Visualization Card
  Widget _buildDataVisualizationCard(
    BuildContext context,
    Map<String, dynamic> analysis,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_rounded,
                  color: Colors.purple,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Data Visualization',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 18 : 22,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 20 : 24),

            // Nutrient Bar Chart
            SizedBox(
              height: isMobile ? 200 : 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 1.0,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const titles = ['pH', 'N', 'P', 'K', 'OM'];
                          if (value.toInt() < titles.length) {
                            return Text(
                              titles[value.toInt()],
                              style: TextStyle(fontSize: isMobile ? 12 : 14),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(1),
                            style: TextStyle(fontSize: isMobile ? 10 : 12),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: (analysis['ph'] ?? 7.0) / 14.0,
                          color: Colors.blue,
                          width:
                              isMobile // Continuation from the data visualization card - completing the BarChart
                              ? 16
                              : 20,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: analysis['nitrogen'] ?? 0.25,
                          color: Colors.green,
                          width: isMobile ? 16 : 20,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 2,
                      barRods: [
                        BarChartRodData(
                          toY: analysis['phosphorus'] ?? 0.20,
                          color: Colors.orange,
                          width: isMobile ? 16 : 20,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 3,
                      barRods: [
                        BarChartRodData(
                          toY: analysis['potassium'] ?? 0.15,
                          color: Colors.red,
                          width: isMobile ? 16 : 20,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 4,
                      barRods: [
                        BarChartRodData(
                          toY: (analysis['organic_matter'] ?? 3.0) / 10.0,
                          color: Colors.brown,
                          width: isMobile ? 16 : 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: isMobile ? 16 : 20),

            // pH Level Indicator
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.science_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: isMobile ? 24 : 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Soil pH Level: ${(analysis['ph'] ?? 7.0).toStringAsFixed(1)}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getPhDescription(analysis['ph'] ?? 7.0),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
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

  String _getPhDescription(double ph) {
    if (ph < 6.0) return 'Acidic - May need lime treatment';
    if (ph > 7.5) return 'Alkaline - May need sulfur amendment';
    return 'Optimal - Good for most crops';
  }

  // Analysis Result Card
  Widget _buildAnalysisResultCard(
    BuildContext context,
    Map<String, dynamic> analysis,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getStatusColor(analysis['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.assessment_rounded,
                    color: _getStatusColor(analysis['status']),
                    size: isMobile ? 24 : 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Soil Analysis Report',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 18 : 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat(
                          'MMM dd, yyyy',
                        ).format(analysis['date'] ?? DateTime.now()),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(analysis['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(
                        analysis['status'],
                      ).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    analysis['status'] ?? 'Fair',
                    style: TextStyle(
                      color: _getStatusColor(analysis['status']),
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: isMobile ? 20 : 24),

            // Location and AI Badge
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          analysis['location'] ?? 'Unknown Location',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontSize: isMobile ? 13 : 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (analysis['ai_generated'] == true) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Gemini AI',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: isMobile ? 10 : 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),

            SizedBox(height: isMobile ? 16 : 20),

            // Analysis Summary
            Container(
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analysis Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 16 : 18,
                    ),
                  ),
                  SizedBox(height: isMobile ? 8 : 12),
                  Text(
                    analysis['analysis_summary'] ?? 'No summary available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      fontSize: isMobile ? 14 : 15,
                    ),
                  ),
                  if (analysis['soil_health_score'] != null) ...[
                    SizedBox(height: isMobile ? 12 : 16),
                    Row(
                      children: [
                        Text(
                          'Soil Health Score: ',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${analysis['soil_health_score']}/100',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _getScoreColor(
                                  analysis['soil_health_score'],
                                ),
                              ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'excellent':
        return Colors.green;
      case 'good':
        return Colors.blue;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getScoreColor(int? score) {
    if (score == null) return Colors.grey;
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  // Nutrients Card
  Widget _buildNutrientsCard(
    BuildContext context,
    Map<String, dynamic> analysis,
    bool isMobile,
    bool isTablet,
  ) {
    final nutrients = [
      {
        'name': 'pH Level',
        'value': analysis['ph'] ?? 7.0,
        'unit': '',
        'icon': Icons.science_rounded,
        'color': Colors.blue,
      },
      {
        'name': 'Nitrogen (N)',
        'value': analysis['nitrogen'] ?? 0.25,
        'unit': '%',
        'icon': Icons.eco_rounded,
        'color': Colors.green,
      },
      {
        'name': 'Phosphorus (P)',
        'value': analysis['phosphorus'] ?? 0.20,
        'unit': '%',
        'icon': Icons.local_florist_rounded,
        'color': Colors.orange,
      },
      {
        'name': 'Potassium (K)',
        'value': analysis['potassium'] ?? 0.15,
        'unit': '%',
        'icon': Icons.agriculture_rounded,
        'color': Colors.red,
      },
      {
        'name': 'Organic Matter',
        'value': analysis['organic_matter'] ?? 3.0,
        'unit': '%',
        'icon': Icons.compost_rounded,
        'color': Colors.brown,
      },
      {
        'name': 'Sulfur',
        'value': analysis['sulfur'] ?? 15.0,
        'unit': 'ppm',
        'icon': Icons.wb_sunny_rounded,
        'color': Colors.yellow.shade700,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.biotech_rounded,
                  color: Colors.teal,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Nutrient Analysis',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 18 : 22,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 20 : 24),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile
                    ? 2
                    : isTablet
                    ? 3
                    : 3,
                childAspectRatio: isMobile ? 1.2 : 1.3,
                crossAxisSpacing: isMobile ? 12 : 16,
                mainAxisSpacing: isMobile ? 12 : 16,
              ),
              itemCount: nutrients.length,
              itemBuilder: (context, index) {
                final nutrient = nutrients[index];
                return Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                  decoration: BoxDecoration(
                    color: (nutrient['color'] as Color).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (nutrient['color'] as Color).withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        nutrient['icon'] as IconData,
                        color: nutrient['color'] as Color,
                        size: isMobile ? 28 : 32,
                      ),
                      SizedBox(height: isMobile ? 8 : 12),
                      Text(
                        nutrient['name'] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 12 : 13,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isMobile ? 4 : 6),
                      Text(
                        '${(nutrient['value'] as double).toStringAsFixed(nutrient['unit'] == '' ? 1 : 2)}${nutrient['unit']}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: nutrient['color'] as Color,
                              fontSize: isMobile ? 16 : 18,
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Deficiencies and Excesses
            if ((analysis['deficiencies'] as List?)?.isNotEmpty == true ||
                (analysis['excesses'] as List?)?.isNotEmpty == true) ...[
              SizedBox(height: isMobile ? 20 : 24),
              Row(
                children: [
                  if ((analysis['deficiencies'] as List?)?.isNotEmpty ==
                      true) ...[
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(isMobile ? 12 : 16),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.trending_down_rounded,
                                  color: Colors.red,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Deficiencies',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...((analysis['deficiencies'] as List)
                                .map(
                                  (def) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '• $def',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                )
                                .toList()),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if ((analysis['deficiencies'] as List?)?.isNotEmpty == true &&
                      (analysis['excesses'] as List?)?.isNotEmpty == true)
                    const SizedBox(width: 12),
                  if ((analysis['excesses'] as List?)?.isNotEmpty == true) ...[
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(isMobile ? 12 : 16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.trending_up_rounded,
                                  color: Colors.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Excesses',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ...((analysis['excesses'] as List)
                                .map(
                                  (exc) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '• $exc',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                )
                                .toList()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Recommendations Card
  Widget _buildRecommendationsCard(
    BuildContext context,
    Map<String, dynamic> analysis,
    bool isMobile,
    bool isTablet,
  ) {
    final recommendations = List<String>.from(
      analysis['recommendations'] ?? [],
    );

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  color: Colors.amber.shade700,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Smart Recommendations',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 18 : 22,
                    color: Colors.amber.shade700,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 20 : 24),

            ...recommendations.asMap().entries.map((entry) {
              final index = entry.key;
              final recommendation = entry.value;

              return Container(
                margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: isMobile ? 24 : 28,
                      height: isMobile ? 24 : 28,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 12 : 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: isMobile ? 12 : 16),
                    Expanded(
                      child: Text(
                        recommendation,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                          fontSize: isMobile ? 14 : 15,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            // Fertilizer Recommendations if available
            if (analysis['fertilizer_recommendations'] != null) ...[
              SizedBox(height: isMobile ? 16 : 20),
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.eco_rounded, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Fertilizer Recommendations',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Based on your soil analysis, consider applying the recommended fertilizers to optimize crop yields.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Enhanced Crop Recommendations Card with Images
  Widget _buildCropRecommendationsCard(
    BuildContext context,
    Map<String, dynamic> analysis,
    bool isMobile,
    bool isTablet,
  ) {
    final crops = List<Map<String, dynamic>>.from(
      analysis['recommended_crops'] ?? [],
    );

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.agriculture_rounded,
                  color: Colors.green,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Recommended Crops',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 18 : 22,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 20 : 24),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile
                    ? 1
                    : isTablet
                    ? 2
                    : 2,
                childAspectRatio: isMobile ? 1.8 : 1.6,
                crossAxisSpacing: isMobile ? 0 : 16,
                mainAxisSpacing: isMobile ? 12 : 16,
              ),
              itemCount: crops.take(6).length, // Show max 6 crops
              itemBuilder: (context, index) {
                final crop = crops[index];
                final suitability =
                    crop['suitability'] ?? crop['suitability_score'] ?? 70;

                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Crop Image
                      Expanded(
                        flex: 3,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                            color: Colors.grey.shade200,
                          ),
                          child:
                              crop['image_url'] != null &&
                                  (crop['image_url'] as String).isNotEmpty
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                  child: Image.network(
                                    crop['image_url'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildCropPlaceholder(
                                        crop['name'] ?? 'Crop',
                                      );
                                    },
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                            ),
                                          );
                                        },
                                  ),
                                )
                              : _buildCropPlaceholder(crop['name'] ?? 'Crop'),
                        ),
                      ),

                      // Crop Details
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsets.all(isMobile ? 12 : 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Crop name and suitability
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      crop['name'] ?? 'Unknown Crop',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: isMobile ? 16 : 18,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getSuitabilityColor(
                                        suitability,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${suitability}%',
                                      style: TextStyle(
                                        color: _getSuitabilityColor(
                                          suitability,
                                        ),
                                        fontWeight: FontWeight.bold,
                                        fontSize: isMobile ? 12 : 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Description
                              Expanded(
                                child: Text(
                                  crop['description'] ??
                                      'Suitable for current soil conditions',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontSize: isMobile ? 12 : 13,
                                        height: 1.4,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              if (crop['growing_season'] != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 14,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        crop['growing_season'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontSize: isMobile ? 11 : 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCropPlaceholder(String cropName) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade100, Colors.green.shade200],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.agriculture_rounded,
              size: 40,
              color: Colors.green.shade600,
            ),
            const SizedBox(height: 8),
            Text(
              cropName,
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getSuitabilityColor(int suitability) {
    if (suitability >= 80) return Colors.green;
    if (suitability >= 60) return Colors.blue;
    if (suitability >= 40) return Colors.orange;
    return Colors.red;
  }

  // User Reports Section
  Widget _buildUserReportsSection(
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(
          isMobile
              ? 20
              : isTablet
              ? 28
              : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: Colors.indigo,
                  size: isMobile ? 24 : 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Previous Analysis Reports',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 18 : 22,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                if (!_isLoadingReports)
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: _loadUserReports,
                    tooltip: 'Refresh Reports',
                  ),
              ],
            ),
            SizedBox(height: isMobile ? 20 : 24),

            if (_isLoadingReports) ...[
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Loading your previous reports...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_userReports.isEmpty) ...[
              Container(
                padding: EdgeInsets.all(isMobile ? 32 : 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: isMobile ? 60 : 80,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    SizedBox(height: isMobile ? 16 : 20),
                    Text(
                      'No Previous Reports',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Upload your first soil test PDF to get started with AI analysis',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _userReports.length,
                itemBuilder: (context, index) {
                  final report = _userReports[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(isMobile ? 16 : 20),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            report['status'],
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          report['ai_generated'] == true
                              ? Icons.auto_awesome_rounded
                              : Icons.assessment_rounded,
                          color: _getStatusColor(report['status']),
                          size: isMobile ? 24 : 28,
                        ),
                      ),
                      title: Text(
                        DateFormat(
                          'MMM dd, yyyy - hh:mm a',
                        ).format(report['date']),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 16 : 18,
                            ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            report['location'] ?? 'Unknown Location',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontSize: isMobile ? 14 : 15),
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
                                  color: _getStatusColor(
                                    report['status'],
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  report['status'] ?? 'Fair',
                                  style: TextStyle(
                                    color: _getStatusColor(report['status']),
                                    fontWeight: FontWeight.bold,
                                    fontSize: isMobile ? 11 : 12,
                                  ),
                                ),
                              ),
                              if (report['ai_generated'] == true) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 12,
                                        color: Colors.blue,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Gemini AI',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: isMobile ? 10 : 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'view':
                              _viewReport(report);
                              break;
                            case 'delete':
                              _deleteReport(report['id']);
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'view',
                            child: Row(
                              children: [
                                Icon(Icons.visibility_rounded, size: 18),
                                SizedBox(width: 8),
                                Text('View Report'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_rounded,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      onTap: () => _viewReport(report),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

// Enhanced Processing Methods with Print Statements
// (Removed duplicate _analyzeWithGeminiAI implementation)

  // Enhanced conversion with better crop image handling

  // Helper methods for UI interactions
  void _viewReport(Map<String, dynamic> report) {
    setState(() {
      _currentAnalysis = report;
      _hasReport = true;
    });

    _showSuccessSnackBar(
      'Viewing report from ${DateFormat('MMM dd, yyyy').format(report['date'])}',
    );

    // Scroll to top to show the analysis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _deleteReport(String reportId) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Report'),
          content: const Text(
            'Are you sure you want to delete this soil analysis report? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('soil_reports')
          .doc(reportId)
          .delete();

      await _loadUserReports();
      _showSuccessSnackBar('Report deleted successfully');
    } catch (e) {
      print('Error deleting report: $e');
      _showErrorSnackBar('Failed to delete report');
    }
  }

  void _cancelUpload() {
    _currentUploadTask?.cancel();
    setState(() {
      _isUploading = false;
      _uploadProgress = 0.0;
      _currentProcessingMessage = '';
    });
    _showErrorSnackBar('Upload cancelled');
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.help_outline_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Text('How to Use Enhanced AI Soil Analysis'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1. Upload PDF Report',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• Select a clear, readable soil test PDF\n• Maximum file size: 10MB\n• Ensure text is not blurred or rotated\n',
              ),

              Text(
                '2. Gemini AI Analysis',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• AI extracts nutrient data automatically\n• Generates comprehensive soil health assessment\n• Provides smart crop recommendations\n',
              ),

              Text(
                '3. View Results',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '• Interactive data visualizations\n• Crop recommendations with images\n• Actionable farming recommendations\n• All reports saved to your account',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
