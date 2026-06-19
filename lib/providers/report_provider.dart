import 'dart:async';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/firestore_service.dart';

class ReportProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ReportModel> _reports = [];
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<List<Map<String, dynamic>>>? _reportsSubscription;

  List<ReportModel> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Start listening as soon as the provider is created so screens don't hang
  ReportProvider() {
    init();
  }

  /// INIT REPORT STREAM
  void init() {
    print('📊 ReportProvider: Initializing...');
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Cancel existing subscription
    _reportsSubscription?.cancel();

    try {
      _reportsSubscription =
          _firestoreService.getReportsStream().listen((reportsData) {
        print('📊 ReportProvider: Received ${reportsData.length} reports');

        _reports = reportsData
            .map((data) {
              try {
                return ReportModel.fromFirestore(data, data['id']);
              } catch (e) {
                print('❌ Error parsing report: $e');
                print('   Data: $data');
                return null;
              }
            })
            .whereType<ReportModel>() // Remove nulls
            .toList();

        _isLoading = false;
        notifyListeners();
      }, onError: (error) {
        print('❌ ReportProvider Stream Error: $error');
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      }, onDone: () {
        print('📊 ReportProvider: Stream closed');
        _isLoading = false;
        notifyListeners();
      });
      // Fallback: if no data/error after 5 seconds, stop loading and show message
      Timer(const Duration(seconds: 5), () {
        if (_isLoading && _reports.isEmpty && _errorMessage == null) {
          _isLoading = false;
          _errorMessage = 'No reports available or network issue.';
          notifyListeners();
          print('⏱️ ReportProvider: Fallback triggered — no data after 5s');
        }
      });
    } catch (e) {
      print('❌ ReportProvider Init Error: $e');
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// FILTER REPORTS
  List<ReportModel> getFilteredReports(String filter) {
    if (filter == 'All') return _reports;

    return _reports.where((report) {
      if (filter == 'Pending') return report.status == 'pending';
      if (filter == 'Resolved') return report.status == 'resolved';
      if (filter == 'In Progress') return report.status == 'in_progress';
      return true;
    }).toList();
  }

  /// UPVOTE REPORT
  Future<bool> upvoteReport(String reportId) async {
    try {
      final success = await _firestoreService.upvoteReport(reportId);
      if (success) {
        // Optimistically update local data
        final index = _reports.indexWhere((r) => r.id == reportId);
        if (index != -1) {
          final oldReport = _reports[index];
          final updatedReport = ReportModel(
            id: oldReport.id,
            title: oldReport.title,
            description: oldReport.description,
            location: oldReport.location,
            category: oldReport.category,
            status: oldReport.status,
            userId: oldReport.userId,
            userName: oldReport.userName,
            createdAt: oldReport.createdAt,
            votes: oldReport.votes + 1,
            comments: oldReport.comments,
            imageUrls: oldReport.imageUrls,
          );

          _reports[index] = updatedReport;
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      print('❌ Upvote error: $e');
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// CLEAR ERROR
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// REFRESH REPORTS
  Future<void> refreshReports() async {
    _reportsSubscription?.cancel();
    init();
  }

  @override
  void dispose() {
    print('📊 ReportProvider: Disposing...');
    _reportsSubscription?.cancel();
    super.dispose();
  }
}
