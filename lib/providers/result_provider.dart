import 'package:flutter/foundation.dart';
import '../models/result_model.dart';
import '../services/result_service.dart';

class ResultProvider with ChangeNotifier {
  final ResultService _service = ResultService();

  List<ResultModel> _results = [];
  List<ResultModel> _rankings = [];
  List<ResultModel> _allTimeRankings = [];
  bool _isLoading = false;
  String? _error;
  int _selectedYear = DateTime.now().year;
  String? _selectedStandard;

  List<ResultModel> get results => _results;
  List<ResultModel> get rankings => _rankings;
  List<ResultModel> get allTimeRankings => _allTimeRankings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get selectedYear => _selectedYear;
  String? get selectedStandard => _selectedStandard;

  Future<void> loadResults() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _results = await _service.getResults(
        year: _selectedYear,
        standard: _selectedStandard,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRankings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final futures = await Future.wait([
        _service.getRankings(
          year: _selectedYear,
          standard: _selectedStandard,
        ),
        _service.getAllTimeRankings(limit: 10),
      ]);
      
      _rankings = futures[0];
      _allTimeRankings = futures[1];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> uploadResult(ResultModel result) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final uploaded = await _service.uploadResult(result);
      _results.insert(0, uploaded);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setYear(int year) {
    _selectedYear = year;
    notifyListeners();
  }

  void setStandard(String? standard) {
    _selectedStandard = standard;
    notifyListeners();
  }
}
