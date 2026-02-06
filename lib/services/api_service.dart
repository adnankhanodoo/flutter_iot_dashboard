import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device.dart';
import '../models/alert.dart';
import '../models/site.dart';

class ApiService {
  // Replace with your Odoo server URL
  static const String baseUrl = 'YOUR_ODOO_SERVER_URL'; // e.g., 'https://your-odoo.com'
  static const String database = 'YOUR_DATABASE_NAME';
  
  String? _sessionId;
  int? _userId;
  
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Login to Odoo
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/web/session/authenticate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'jsonrpc': '2.0',
          'params': {
            'db': database,
            'login': username,
            'password': password,
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] != null && data['result']['uid'] != false) {
          _sessionId = response.headers['set-cookie'];
          _userId = data['result']['uid'];
          
          // Save credentials
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('session_id', _sessionId!);
          await prefs.setInt('user_id', _userId!);
          await prefs.setString('username', username);
          
          return {'success': true, 'userId': _userId};
        }
      }
      return {'success': false, 'error': 'Invalid credentials'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    _sessionId = prefs.getString('session_id');
    _userId = prefs.getInt('user_id');
    return _sessionId != null && _userId != null;
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _sessionId = null;
    _userId = null;
  }

  // Generic Odoo RPC call
  Future<Map<String, dynamic>> _call(String model, String method, List args, [Map<String, dynamic>? kwargs]) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/web/dataset/call_kw'),
        headers: {
          'Content-Type': 'application/json',
          'Cookie': _sessionId ?? '',
        },
        body: jsonEncode({
          'jsonrpc': '2.0',
          'params': {
            'model': model,
            'method': method,
            'args': args,
            'kwargs': kwargs ?? {},
          },
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result'] ?? {};
      }
      throw Exception('API call failed: ${response.statusCode}');
    } catch (e) {
      throw Exception('API error: $e');
    }
  }

  // Fetch all devices
  Future<List<Device>> fetchDevices({String? status, int? siteId, int? roomId}) async {
    List<dynamic> domain = [];
    
    if (status != null) {
      domain.add(['status', '=', status]);
    }
    if (siteId != null) {
      domain.add(['site_id', '=', siteId]);
    }
    if (roomId != null) {
      domain.add(['room_id', '=', roomId]);
    }

    final result = await _call(
      'iot.device',
      'search_read',
      [domain],
      {
        'fields': [
          'name', 'device_id', 'device_type', 'status', 'room_id', 'site_id',
          'manufacturer', 'model', 'serial_number', 'ip_address', 'mac_address',
          'last_reading', 'last_online', 'last_reading_date', 'alert_count'
        ],
        'limit': 1000,
      },
    );

    return (result as List).map((json) => Device.fromJson(json)).toList();
  }

  // Fetch all alerts
  Future<List<Alert>> fetchAlerts({String? state, String? priority}) async {
    List<dynamic> domain = [];
    
    if (state != null) {
      domain.add(['state', '=', state]);
    }
    if (priority != null) {
      domain.add(['priority', '=', priority]);
    }

    final result = await _call(
      'iot.alert',
      'search_read',
      [domain],
      {
        'fields': [
          'title', 'alert_type', 'priority', 'state', 'description',
          'device_id', 'room_id', 'site_id', 'detected_at',
          'acknowledged_at', 'acknowledged_by', 'resolved_at', 'resolved_by',
          'resolution_notes', 'assigned_to'
        ],
        'order': 'detected_at desc',
        'limit': 500,
      },
    );

    return (result as List).map((json) => Alert.fromJson(json)).toList();
  }

  // Fetch all sites
  Future<List<Site>> fetchSites() async {
    final result = await _call(
      'iot.site',
      'search_read',
      [[]],
      {
        'fields': [
          'name', 'code', 'client_id', 'address', 'latitude', 'longitude',
          'room_count', 'device_count', 'alert_count', 'last_sync_date'
        ],
        'limit': 500,
      },
    );

    return (result as List).map((json) => Site.fromJson(json)).toList();
  }

  // Fetch all rooms
  Future<List<Room>> fetchRooms({int? siteId}) async {
    List<dynamic> domain = [];
    if (siteId != null) {
      domain.add(['site_id', '=', siteId]);
    }

    final result = await _call(
      'iot.room',
      'search_read',
      [domain],
      {
        'fields': [
          'name', 'code', 'site_id', 'floor', 'room_type',
          'device_count', 'alert_count'
        ],
        'limit': 500,
      },
    );

    return (result as List).map((json) => Room.fromJson(json)).toList();
  }

  // Acknowledge alert
  Future<bool> acknowledgeAlert(int alertId) async {
    try {
      await _call('iot.alert', 'action_acknowledge', [[alertId]]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Resolve alert
  Future<bool> resolveAlert(int alertId, String resolutionNotes) async {
    try {
      await _call('iot.alert', 'action_resolve', [[alertId]], {
        'resolution_notes': resolutionNotes,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Control device (turn on/off)
  Future<bool> controlDevice(int deviceId, bool turnOn) async {
    try {
      // This would need to be implemented in your Odoo module
      await _call('iot.device', 'action_control', [[deviceId]], {
        'action': turnOn ? 'turn_on' : 'turn_off',
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Refresh device status
  Future<bool> refreshDeviceStatus(int deviceId) async {
    try {
      await _call('iot.device', 'action_refresh_status', [[deviceId]]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get dashboard statistics
  Future<Map<String, int>> getDashboardStats() async {
    try {
      final devices = await fetchDevices();
      final alerts = await fetchAlerts();
      final sites = await fetchSites();

      final onlineDevices = devices.where((d) => d.isOnline).length;
      final offlineDevices = devices.where((d) => d.isOffline).length;
      final activeAlerts = alerts.where((a) => a.isNew || a.isInProgress).length;
      final criticalAlerts = alerts.where((a) => a.isCritical).length;

      return {
        'total_devices': devices.length,
        'online_devices': onlineDevices,
        'offline_devices': offlineDevices,
        'total_sites': sites.length,
        'active_alerts': activeAlerts,
        'critical_alerts': criticalAlerts,
      };
    } catch (e) {
      return {};
    }
  }
}
