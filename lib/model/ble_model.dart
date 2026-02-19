import 'dart:convert';

class BleDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeen;

  BleDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeen,
  });

  BleDevice copyWith({
    String? id,
    String? name,
    int? rssi,
    DateTime? lastSeen,
  }) {
    return BleDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rssi': rssi,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }

  factory BleDevice.fromJson(Map<String, dynamic> json) {
    return BleDevice(
      id: json['id'] as String,
      name: json['name'] as String,
      rssi: json['rssi'] as int,
      lastSeen: DateTime.parse(json['lastSeen'] as String),
    );
  }

  // Helper method to convert to JSON string
  String toJsonString() => json.encode(toJson());

  // Helper method to create from JSON string
  static BleDevice fromJsonString(String jsonString) {
    return BleDevice.fromJson(json.decode(jsonString));
  }
}