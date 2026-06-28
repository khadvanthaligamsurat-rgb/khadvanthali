import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/celebration_model.dart';
import '../services/celebration_service.dart';

class CelebrationProvider extends ChangeNotifier {
  final CelebrationService _service = CelebrationService();

  List<CelebrationModel> _active = [];
  List<CelebrationModel> _all = [];
  bool _isLoading = false;
  String? _error;

  List<CelebrationModel> get active => _active;
  List<CelebrationModel> get all => _all;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadActive() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _active = await _service.loadActive();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _service.loadAll();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> create({
    required String title,
    String? description,
    required List<Uint8List> imageBytes,
    required List<String> fileNames,
    required String uploadedById,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final urls = <String>[];
      for (int i = 0; i < imageBytes.length; i++) {
        final url = await _service.uploadImage(imageBytes[i], fileNames[i]);
        urls.add(url);
      }
      final created = await _service.create(
        title: title,
        description: description,
        imageUrls: urls,
        uploadedById: uploadedById,
      );
      _all.insert(0, created);
      _active.insert(0, created);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleActive(String id, bool isActive) async {
    try {
      await _service.toggleActive(id, isActive);
      final idx = _all.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final c = _all[idx];
        final updated = CelebrationModel(
          id: c.id,
          title: c.title,
          description: c.description,
          imageUrls: c.imageUrls,
          isActive: isActive,
          uploadedById: c.uploadedById,
          createdAt: c.createdAt,
        );
        _all[idx] = updated;
        if (isActive) {
          _active.insert(0, updated);
        } else {
          _active.removeWhere((c) => c.id == id);
        }
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await _service.delete(id);
      _all.removeWhere((c) => c.id == id);
      _active.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
