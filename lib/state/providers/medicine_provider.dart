import 'package:flutter/material.dart';
import '../../data/models/medicine_model.dart';
import '../../data/repositories/medicine_repository.dart';

class MedicineProvider with ChangeNotifier {
  final MedicineRepository _repository = MedicineRepository();

  List<MedicineModel> _medicines = [];
  List<MedicineModel> _todayMedicines = [];
  bool _isLoading = false;
  String? _error;

  List<MedicineModel> get medicines => _medicines;
  List<MedicineModel> get todayMedicines => _todayMedicines;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMedicinesForDate(DateTime date) async {
    _isLoading = true;
    notifyListeners();

    try {
      _medicines = await _repository.getAllActiveMedicines();
      _todayMedicines = _medicines.where((medicine) {
        return medicine.shouldTakeToday(date);
      }).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMedicine(MedicineModel medicine) async {
    try {
      await _repository.addMedicine(medicine);
      await loadMedicinesForDate(DateTime.now());
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMedicine(MedicineModel medicine) async {
    try {
      await _repository.updateMedicine(medicine);
      await loadMedicinesForDate(DateTime.now());
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMedicine(int id) async {
    try {
      await _repository.deleteMedicine(id);
      await loadMedicinesForDate(DateTime.now());
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<MedicineModel?> getMedicineById(int id) async {
    try {
      return await _repository.getMedicineById(id);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }
}