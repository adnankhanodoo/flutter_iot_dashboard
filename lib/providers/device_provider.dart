import 'package:flutter/foundation.dart';
import '../models/device.dart';
import '../services/api_service.dart';

class DeviceProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Device> _devices = [];
  bool _isLoading = false;
  String? _error;
  String _selectedFilter = 'all'; // all, online, offline, error
  
  List<Device> get devices {
    if (_selectedFilter == 'all') return _devices;
    return _devices.where((d) => d.status.toLowerCase() == _selectedFilter).toList();
  }
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedFilter => _selectedFilter;
  
  int get totalDevices => _devices.length;
  int get onlineDevices => _devices.where((d) => d.isOnline).length;
  int get offlineDevices => _devices.where((d) => d.isOffline).length;

  Future<void> fetchDevices({String? status, int? siteId, int? roomId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _devices = await _apiService.fetchDevices(
        status: status,
        siteId: siteId,
        roomId: roomId,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Device? getDeviceById(int id) {
    try {
      return _devices.firstWhere((device) => device.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> controlDevice(int deviceId, bool turnOn) async {
    try {
      final success = await _apiService.controlDevice(deviceId, turnOn);
      if (success) {
        await fetchDevices(); // Refresh list
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> refreshDeviceStatus(int deviceId) async {
    try {
      final success = await _apiService.refreshDeviceStatus(deviceId);
      if (success) {
        await fetchDevices(); // Refresh list
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  List<Device> searchDevices(String query) {
    if (query.isEmpty) return devices;
    
    query = query.toLowerCase();
    return devices.where((device) {
      return device.name.toLowerCase().contains(query) ||
             device.deviceId.toLowerCase().contains(query) ||
             (device.siteName?.toLowerCase().contains(query) ?? false) ||
             (device.roomName?.toLowerCase().contains(query) ?? false);
    }).toList();
  }
}
