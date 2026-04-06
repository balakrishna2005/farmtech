import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

class SoilTestService {
  static final SoilTestService _instance = SoilTestService._internal();
  factory SoilTestService() => _instance;
  SoilTestService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Upload soil test file to Firebase Storage
  Future<String?> uploadSoilTestFile({
    required Uint8List fileBytes,
    required String fileName,
    required String userId,
    Function(double)? onProgress,
  }) async {
    try {
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String path = 'soil_reports/$userId/$timestamp-$fileName';

      final Reference ref = _storage.ref().child(path);
      final UploadTask uploadTask = ref.putData(
        fileBytes,
        SettableMetadata(contentType: _getMimeType(fileName)),
      );

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        if (onProgress != null) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        }
      });

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading file: $e');
      return null;
    }
  }

  // Save soil analysis to Firestore
  Future<String?> saveSoilAnalysis({
    required Map<String, dynamic> analysisData,
    String? fileUrl,
  }) async {
    if (currentUser == null) return null;

    try {
      final String userId = currentUser!.uid;

      final Map<String, dynamic> dataToSave = {
        ...analysisData,
        'userId': userId,
        'file_url': fileUrl,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
        'date': analysisData['date'] is DateTime
            ? Timestamp.fromDate(analysisData['date'])
            : analysisData['date'],
      };

      // Add the soil report
      final DocumentReference docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('soil_reports')
          .add(dataToSave);

      // Update user's soil report statistics
      await _updateUserSoilStats(userId);

      return docRef.id;
    } catch (e) {
      print('Error saving soil analysis: $e');
      return null;
    }
  }

  // Get user's soil reports
  Future<List<Map<String, dynamic>>> getUserSoilReports({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    if (currentUser == null) return [];

    try {
      Query query = _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .orderBy('created_at', descending: true);

      if (limit > 0) {
        query = query.limit(limit);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final QuerySnapshot snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'date': data['date'] is Timestamp
              ? (data['date'] as Timestamp).toDate()
              : data['date'] ?? DateTime.now(),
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
          'recommended_crops': _parseCrops(data['recommended_crops']),
          'deficiencies': List<String>.from(data['deficiencies'] ?? []),
          'excesses': List<String>.from(data['excesses'] ?? []),
          'ai_generated': data['ai_generated'] ?? false,
          'file_url': data['file_url'],
          'created_at': data['created_at'],
          'updated_at': data['updated_at'],
        };
      }).toList();
    } catch (e) {
      print('Error loading user soil reports: $e');
      return [];
    }
  }

  // Get single soil report by ID
  Future<Map<String, dynamic>?> getSoilReportById(String reportId) async {
    if (currentUser == null) return null;

    try {
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .doc(reportId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      return {
        'id': doc.id,
        'date': data['date'] is Timestamp
            ? (data['date'] as Timestamp).toDate()
            : data['date'] ?? DateTime.now(),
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
        'recommended_crops': _parseCrops(data['recommended_crops']),
        'deficiencies': List<String>.from(data['deficiencies'] ?? []),
        'excesses': List<String>.from(data['excesses'] ?? []),
        'ai_generated': data['ai_generated'] ?? false,
        'file_url': data['file_url'],
        'created_at': data['created_at'],
        'updated_at': data['updated_at'],
      };
    } catch (e) {
      print('Error getting soil report: $e');
      return null;
    }
  }

  // Update soil report
  Future<bool> updateSoilReport({
    required String reportId,
    required Map<String, dynamic> updates,
  }) async {
    if (currentUser == null) return false;

    try {
      final Map<String, dynamic> dataToUpdate = {
        ...updates,
        'updated_at': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .doc(reportId)
          .update(dataToUpdate);

      return true;
    } catch (e) {
      print('Error updating soil report: $e');
      return false;
    }
  }

  // Delete soil report
  Future<bool> deleteSoilReport(String reportId) async {
    if (currentUser == null) return false;

    try {
      // Get the report first to delete associated file
      final doc = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .doc(reportId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final fileUrl = data['file_url'] as String?;

        // Delete the document
        await doc.reference.delete();

        // Delete associated file from storage if exists
        if (fileUrl != null && fileUrl.isNotEmpty) {
          try {
            final ref = _storage.refFromURL(fileUrl);
            await ref.delete();
          } catch (e) {
            print('Error deleting file from storage: $e');
            // Continue even if file deletion fails
          }
        }

        // Update user statistics
        await _updateUserSoilStats(currentUser!.uid);

        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting soil report: $e');
      return false;
    }
  }

  // Get user's soil test statistics
  Future<Map<String, dynamic>> getUserSoilStats() async {
    if (currentUser == null) {
      return {
        'total_reports': 0,
        'ai_reports': 0,
        'manual_reports': 0,
        'latest_test_date': null,
        'average_ph': 0.0,
        'reports_this_month': 0,
        'soil_health_trend': 'No data',
      };
    }

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .get();

      final reports = snapshot.docs;
      if (reports.isEmpty) {
        return {
          'total_reports': 0,
          'ai_reports': 0,
          'manual_reports': 0,
          'latest_test_date': null,
          'average_ph': 0.0,
          'reports_this_month': 0,
          'soil_health_trend': 'No data',
        };
      }

      final totalReports = reports.length;
      int aiReports = 0;
      double totalPh = 0.0;
      DateTime? latestDate;
      int reportsThisMonth = 0;
      final currentMonth = DateTime.now().month;
      final currentYear = DateTime.now().year;

      for (final doc in reports) {
        final data = doc.data() as Map<String, dynamic>;

        // Count AI reports
        if (data['ai_generated'] == true) {
          aiReports++;
        }

        // Calculate average pH
        final ph = data['ph']?.toDouble() ?? 0.0;
        if (ph > 0) {
          totalPh += ph;
        }

        // Find latest test date
        final date = data['date'] is Timestamp
            ? (data['date'] as Timestamp).toDate()
            : data['date'];

        if (date != null && (latestDate == null || date.isAfter(latestDate))) {
          latestDate = date;
        }

        // Count reports this month
        if (date != null &&
            date.month == currentMonth &&
            date.year == currentYear) {
          reportsThisMonth++;
        }
      }

      final averagePh = totalReports > 0 ? totalPh / totalReports : 0.0;
      final manualReports = totalReports - aiReports;

      // Simple trend calculation based on recent reports
      String healthTrend = 'Stable';
      if (totalReports >= 2) {
        final recentReports = reports.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final date = data['date'] is Timestamp
              ? (data['date'] as Timestamp).toDate()
              : data['date'];
          return date != null && DateTime.now().difference(date).inDays <= 90;
        }).toList();

        if (recentReports.length >= 2) {
          // Compare average status of recent reports
          final recentStatuses = recentReports.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'Fair';
            return _getStatusScore(status);
          }).toList();

          final averageRecent =
              recentStatuses.reduce((a, b) => a + b) / recentStatuses.length;

          if (averageRecent > 2.5) {
            healthTrend = 'Improving';
          } else if (averageRecent < 1.5) {
            healthTrend = 'Declining';
          }
        }
      }

      return {
        'total_reports': totalReports,
        'ai_reports': aiReports,
        'manual_reports': manualReports,
        'latest_test_date': latestDate,
        'average_ph': averagePh,
        'reports_this_month': reportsThisMonth,
        'soil_health_trend': healthTrend,
      };
    } catch (e) {
      print('Error getting user soil stats: $e');
      return {
        'total_reports': 0,
        'ai_reports': 0,
        'manual_reports': 0,
        'latest_test_date': null,
        'average_ph': 0.0,
        'reports_this_month': 0,
        'soil_health_trend': 'Error',
      };
    }
  }

  // Search soil reports
  Future<List<Map<String, dynamic>>> searchSoilReports({
    String? query,
    String? status,
    bool? aiGenerated,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    if (currentUser == null) return [];

    try {
      Query firestoreQuery = _firestore
          .collection('users')
          .doc(currentUser!.uid)
          .collection('soil_reports')
          .orderBy('created_at', descending: true);

      // Apply filters
      if (status != null && status.isNotEmpty) {
        firestoreQuery = firestoreQuery.where('status', isEqualTo: status);
      }

      if (aiGenerated != null) {
        firestoreQuery = firestoreQuery.where(
          'ai_generated',
          isEqualTo: aiGenerated,
        );
      }

      if (fromDate != null) {
        firestoreQuery = firestoreQuery.where(
          'date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(fromDate),
        );
      }

      if (toDate != null) {
        firestoreQuery = firestoreQuery.where(
          'date',
          isLessThanOrEqualTo: Timestamp.fromDate(toDate),
        );
      }

      final QuerySnapshot snapshot = await firestoreQuery.get();
      List<Map<String, dynamic>> results = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'date': data['date'] is Timestamp
              ? (data['date'] as Timestamp).toDate()
              : data['date'] ?? DateTime.now(),
          'location': data['location'] ?? 'Unknown Location',
          'ph': data['ph']?.toDouble() ?? 0.0,
          'nitrogen': data['nitrogen']?.toDouble() ?? 0.0,
          'phosphorus': data['phosphorus']?.toDouble() ?? 0.0,
          'potassium': data['potassium']?.toDouble() ?? 0.0,
          'organic_matter': data['organic_matter']?.toDouble() ?? 0.0,
          'sulfur': data['sulfur']?.toDouble() ?? 0.0,
          'zinc': data['zinc']?.toDouble() ?? 0.0,
          'iron': data['iron']?.toDouble() ?? 0.0,
          'status': data['status'] ?? 'Fair',
          'analysis_summary': data['analysis_summary'],
          'recommendations': List<String>.from(data['recommendations'] ?? []),
          'recommended_crops': _parseCrops(data['recommended_crops']),
          'ai_generated': data['ai_generated'] ?? false,
          'file_url': data['file_url'],
        };
      }).toList();

      // Apply text search if query is provided
      if (query != null && query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        results = results.where((report) {
          final location = (report['location'] as String).toLowerCase();
          final summary = (report['analysis_summary'] as String? ?? '')
              .toLowerCase();
          final recommendations = (report['recommendations'] as List<String>)
              .join(' ')
              .toLowerCase();

          return location.contains(lowerQuery) ||
              summary.contains(lowerQuery) ||
              recommendations.contains(lowerQuery);
        }).toList();
      }

      return results;
    } catch (e) {
      print('Error searching soil reports: $e');
      return [];
    }
  }

  // Private helper methods
  Future<void> _updateUserSoilStats(String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('soil_reports')
          .get();

      final reportCount = snapshot.docs.length;
      final aiReportCount = snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['ai_generated'] == true;
      }).length;

      await _firestore.collection('users').doc(userId).set({
        'soil_reports_count': reportCount,
        'ai_soil_reports_count': aiReportCount,
        'last_soil_test': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error updating user soil stats: $e');
    }
  }

  List<Map<String, dynamic>> _parseCrops(dynamic cropsData) {
    if (cropsData == null) return [];

    return List<Map<String, dynamic>>.from(
      (cropsData as List).map((crop) => Map<String, dynamic>.from(crop)),
    );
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
        return 'image/jpeg';
    }
  }

  int _getStatusScore(String status) {
    switch (status) {
      case 'Excellent':
        return 4;
      case 'Good':
        return 3;
      case 'Fair':
        return 2;
      case 'Poor':
        return 1;
      default:
        return 2;
    }
  }

  // Export soil reports data (for backup or sharing)
  Future<List<Map<String, dynamic>>> exportSoilReports() async {
    if (currentUser == null) return [];

    try {
      final reports = await getUserSoilReports(limit: 0); // Get all reports

      return reports.map((report) {
        // Remove internal fields for export
        final exportReport = Map<String, dynamic>.from(report);
        exportReport.remove('id');
        exportReport.remove('created_at');
        exportReport.remove('updated_at');
        exportReport.remove('file_url');

        return exportReport;
      }).toList();
    } catch (e) {
      print('Error exporting soil reports: $e');
      return [];
    }
  }

  // Batch operations for multiple reports
  Future<bool> batchDeleteReports(List<String> reportIds) async {
    if (currentUser == null || reportIds.isEmpty) return false;

    try {
      final WriteBatch batch = _firestore.batch();

      for (final reportId in reportIds) {
        final docRef = _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .collection('soil_reports')
            .doc(reportId);

        batch.delete(docRef);
      }

      await batch.commit();
      await _updateUserSoilStats(currentUser!.uid);

      return true;
    } catch (e) {
      print('Error batch deleting reports: $e');
      return false;
    }
  }
}
