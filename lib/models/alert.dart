class Alert {
  final int id;
  final String title;
  final String alertType;
  final String priority;
  final String state;
  final String? description;
  final int? deviceId;
  final String? deviceName;
  final int? roomId;
  final String? roomName;
  final int? siteId;
  final String? siteName;
  final DateTime detectedAt;
  final DateTime? acknowledgedAt;
  final String? acknowledgedBy;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final String? resolutionNotes;
  final int? assignedTo;
  final String? assignedToName;

  Alert({
    required this.id,
    required this.title,
    required this.alertType,
    required this.priority,
    required this.state,
    this.description,
    this.deviceId,
    this.deviceName,
    this.roomId,
    this.roomName,
    this.siteId,
    this.siteName,
    required this.detectedAt,
    this.acknowledgedAt,
    this.acknowledgedBy,
    this.resolvedAt,
    this.resolvedBy,
    this.resolutionNotes,
    this.assignedTo,
    this.assignedToName,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      title: json['title'] ?? 'Alert',
      alertType: json['alert_type'] ?? 'info',
      priority: json['priority'] ?? '1',
      state: json['state'] ?? 'new',
      description: json['description'],
      deviceId: json['device_id']?[0],
      deviceName: json['device_id']?[1],
      roomId: json['room_id']?[0],
      roomName: json['room_id']?[1],
      siteId: json['site_id']?[0],
      siteName: json['site_id']?[1],
      detectedAt: DateTime.parse(json['detected_at']),
      acknowledgedAt: json['acknowledged_at'] != null 
          ? DateTime.parse(json['acknowledged_at']) 
          : null,
      acknowledgedBy: json['acknowledged_by']?[1],
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at']) 
          : null,
      resolvedBy: json['resolved_by']?[1],
      resolutionNotes: json['resolution_notes'],
      assignedTo: json['assigned_to']?[0],
      assignedToName: json['assigned_to']?[1],
    );
  }

  bool get isNew => state == 'new';
  bool get isInProgress => state == 'in_progress';
  bool get isResolved => state == 'resolved';
  bool get isClosed => state == 'closed';
  
  bool get isCritical => alertType == 'critical';
  bool get isError => alertType == 'error';
  bool get isWarning => alertType == 'warning';
  bool get isInfo => alertType == 'info';

  int get priorityLevel {
    switch (priority) {
      case '3': return 3; // Very High
      case '2': return 2; // High
      case '1': return 1; // Normal
      default: return 0;  // Low
    }
  }
}
