class Site {
  final int id;
  final String name;
  final String code;
  final int? clientId;
  final String? clientName;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int roomCount;
  final int deviceCount;
  final int activeAlerts;
  final DateTime? lastSyncDate;

  Site({
    required this.id,
    required this.name,
    required this.code,
    this.clientId,
    this.clientName,
    this.address,
    this.latitude,
    this.longitude,
    this.roomCount = 0,
    this.deviceCount = 0,
    this.activeAlerts = 0,
    this.lastSyncDate,
  });

  factory Site.fromJson(Map<String, dynamic> json) {
    return Site(
      id: json['id'],
      name: json['name'] ?? 'Unknown Site',
      code: json['code'] ?? '',
      clientId: json['client_id']?[0],
      clientName: json['client_id']?[1],
      address: json['address'],
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      roomCount: json['room_count'] ?? 0,
      deviceCount: json['device_count'] ?? 0,
      activeAlerts: json['alert_count'] ?? 0,
      lastSyncDate: json['last_sync_date'] != null 
          ? DateTime.parse(json['last_sync_date']) 
          : null,
    );
  }

  bool get hasLocation => latitude != null && longitude != null;
}

class Room {
  final int id;
  final String name;
  final String code;
  final int? siteId;
  final String? siteName;
  final String? floor;
  final String? roomType;
  final int deviceCount;
  final int activeAlerts;

  Room({
    required this.id,
    required this.name,
    required this.code,
    this.siteId,
    this.siteName,
    this.floor,
    this.roomType,
    this.deviceCount = 0,
    this.activeAlerts = 0,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      name: json['name'] ?? 'Unknown Room',
      code: json['code'] ?? '',
      siteId: json['site_id']?[0],
      siteName: json['site_id']?[1],
      floor: json['floor'],
      roomType: json['room_type'] ?? 'other',
      deviceCount: json['device_count'] ?? 0,
      activeAlerts: json['alert_count'] ?? 0,
    );
  }

  String get displayName {
    if (floor != null && floor!.isNotEmpty) {
      return '$name (Floor $floor)';
    }
    return name;
  }

  String get roomTypeLabel {
    switch (roomType) {
      case 'office': return 'Office';
      case 'meeting_room': return 'Meeting Room';
      case 'warehouse': return 'Warehouse';
      case 'production': return 'Production Area';
      case 'server_room': return 'Server Room';
      case 'storage': return 'Storage';
      default: return 'Other';
    }
  }
}
