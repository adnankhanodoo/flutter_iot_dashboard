import 'package:flutter/foundation.dart';
import '../models/alert.dart';
import '../models/site.dart';
import '../services/api_service.dart';

class AlertProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Alert> _alerts = [];
  bool _isLoading = false;
  String? _error;
  
  List<Alert> get alerts => _alerts;
  List<Alert> get activeAlerts => _alerts.where((a) => a.isNew || a.isInProgress).toList();
  List<Alert> get criticalAlerts => _alerts.where((a) => a.isCritical).toList();
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  int get totalAlerts => _alerts.length;
  int get newAlerts => _alerts.where((a) => a.isNew).length;
  int get inProgressAlerts => _alerts.where((a) => a.isInProgress).length;

  Future<void> fetchAlerts({String? state, String? priority}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _alerts = await _apiService.fetchAlerts(state: state, priority: priority);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> acknowledgeAlert(int alertId) async {
    try {
      final success = await _apiService.acknowledgeAlert(alertId);
      if (success) {
        await fetchAlerts();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Future<bool> resolveAlert(int alertId, String notes) async {
    try {
      final success = await _apiService.resolveAlert(alertId, notes);
      if (success) {
        await fetchAlerts();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  Alert? getAlertById(int id) {
    try {
      return _alerts.firstWhere((alert) => alert.id == id);
    } catch (e) {
      return null;
    }
  }
}

class SiteProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Site> _sites = [];
  List<Room> _rooms = [];
  bool _isLoading = false;
  String? _error;
  
  List<Site> get sites => _sites;
  List<Room> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sites = await _apiService.fetchSites();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRooms({int? siteId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _rooms = await _apiService.fetchRooms(siteId: siteId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Site? getSiteById(int id) {
    try {
      return _sites.firstWhere((site) => site.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Room> getRoomsBySite(int siteId) {
    return _rooms.where((room) => room.siteId == siteId).toList();
  }
}
