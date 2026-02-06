class Device {
  final int id;
  final String name;
  final String deviceId;
  final String deviceType;
  final String status;
  final int? roomId;
  final String? roomName;
  final int? siteId;
  final String? siteName;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final String? ipAddress;
  final String? macAddress;
  final String? lastReading;
  final DateTime? lastOnline;
  final DateTime? lastReadingDate;
  final int activeAlerts;
  final bool canControl;

  Device({
    required this.id,
    required this.name,
    required this.deviceId,
    required this.deviceType,
    required this.status,
    this.roomId,
    this.roomName,
    this.siteId,
    this.siteName,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.ipAddress,
    this.macAddress,
    this.lastReading,
    this.lastOnline,
    this.lastReadingDate,
    this.activeAlerts = 0,
    this.canControl = false,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'],
      name: json['name'] ?? 'Unknown Device',
      deviceId: json['device_id'] ?? '',
      deviceType: json['device_type'] ?? 'other',
      status: json['status'] ?? 'offline',
      roomId: json['room_id']?[0],
      roomName: json['room_id']?[1],
      siteId: json['site_id']?[0],
      siteName: json['site_id']?[1],
      manufacturer: json['manufacturer'],
      model: json['model'],
      serialNumber: json['serial_number'],
      ipAddress: json['ip_address'],
      macAddress: json['mac_address'],
      lastReading: json['last_reading'],
      lastOnline: json['last_online'] != null 
          ? DateTime.parse(json['last_online']) 
          : null,
      lastReadingDate: json['last_reading_date'] != null 
          ? DateTime.parse(json['last_reading_date']) 
          : null,
      activeAlerts: json['alert_count'] ?? 0,
      canControl: _isControllable(json['device_type']),
    );
  }

  static bool _isControllable(String? type) {
    return type == 'actuator' || type == 'controller' || type == 'camera';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'device_id': deviceId,
      'device_type': deviceType,
      'status': status,
    };
  }

  bool get isOnline => status.toLowerCase() == 'online';
  bool get isOffline => status.toLowerCase() == 'offline';
  bool get hasAlerts => activeAlerts > 0;
}
