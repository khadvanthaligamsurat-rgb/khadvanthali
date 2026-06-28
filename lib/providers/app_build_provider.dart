import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/app_build_model.dart';
import '../services/app_build_service.dart';

enum UpdateStatus { none, available, forceRequired }

class AppBuildProvider extends ChangeNotifier {
  final _service = AppBuildService();

  List<AppBuildModel> _builds = [];
  AppBuildModel? _latestBuild;
  bool _isLoading = false;
  bool _isUploading = false;
  String? _error;
  double _uploadProgress = 0;

  // Update check state
  UpdateStatus _updateStatus = UpdateStatus.none;
  int _currentVersionCode = 0;

  List<AppBuildModel> get builds => _builds;
  AppBuildModel? get latestBuild => _latestBuild;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  UpdateStatus get updateStatus => _updateStatus;
  int get currentVersionCode => _currentVersionCode;

  Future<void> loadLatestBuild() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _latestBuild = await _service.getLatestBuild();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllBuilds() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _builds = await _service.getAllBuilds();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Checks the latest published build against the installed version.
  /// Sets [updateStatus] to [UpdateStatus.available] or [UpdateStatus.forceRequired]
  /// if an update is available, otherwise [UpdateStatus.none].
  Future<void> checkForUpdate() async {
    try {
      final info = await PackageInfo.fromPlatform();
      _currentVersionCode = int.tryParse(info.buildNumber) ?? 0;

      final latest = await _service.getLatestBuild();
      _latestBuild = latest;

      if (latest == null || latest.versionCode <= _currentVersionCode) {
        _updateStatus = UpdateStatus.none;
      } else if (latest.isForceUpdate) {
        _updateStatus = UpdateStatus.forceRequired;
      } else {
        _updateStatus = UpdateStatus.available;
      }
    } catch (_) {
      _updateStatus = UpdateStatus.none;
    }
    notifyListeners();
  }

  /// Call this when the user taps "Later" on a non-forced update prompt.
  void dismissUpdate() {
    _updateStatus = UpdateStatus.none;
    notifyListeners();
  }

  Future<bool> publishBuildWithFile({
    required String versionName,
    required int versionCode,
    required Uint8List fileBytes,
    required String fileName,
    String? notes,
    bool isForceUpdate = false,
  }) async {
    _isUploading = true;
    _uploadProgress = 0;
    _error = null;
    notifyListeners();
    try {
      _uploadProgress = 0.3;
      notifyListeners();
      final url = await _service.uploadBuildApk(fileBytes, fileName);
      _uploadProgress = 0.7;
      notifyListeners();
      final build = await _service.publishBuild(
        versionName: versionName,
        versionCode: versionCode,
        downloadUrl: url,
        notes: notes,
        isForceUpdate: isForceUpdate,
      );
      _uploadProgress = 1.0;
      _builds.insert(0, build);
      _latestBuild = build;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isUploading = false;
      _uploadProgress = 0;
      notifyListeners();
    }
  }

  Future<bool> publishBuildWithLink({
    required String versionName,
    required int versionCode,
    required String downloadUrl,
    String? notes,
    bool isForceUpdate = false,
  }) async {
    _isUploading = true;
    _error = null;
    notifyListeners();
    try {
      final build = await _service.publishBuild(
        versionName: versionName,
        versionCode: versionCode,
        downloadUrl: downloadUrl,
        notes: notes,
        isForceUpdate: isForceUpdate,
      );
      _builds.insert(0, build);
      _latestBuild = build;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }
}
