import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  final String addressId;
  final String customerId;
  final String label; // Home, Work, Other
  final String fullAddress;
  final GeoPoint? location;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? instructions;
  final String phone;
  final bool isDefault;
  final DateTime createdAt;

  AddressModel({
    required this.addressId,
    required this.customerId,
    required this.label,
    required this.fullAddress,
    this.location,
    this.building,
    this.floor,
    this.apartment,
    this.instructions,
    required this.phone,
    this.isDefault = false,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'addressId': addressId,
      'customerId': customerId,
      'label': label,
      'fullAddress': fullAddress,
      'location': location,
      'building': building,
      'floor': floor,
      'apartment': apartment,
      'instructions': instructions,
      'phone': phone,
      'isDefault': isDefault,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Map
  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      addressId: map['addressId'] ?? '',
      customerId: map['customerId'] ?? '',
      label: map['label'] ?? 'Other',
      fullAddress: map['fullAddress'] ?? '',
      location: map['location'],
      building: map['building'],
      floor: map['floor'],
      apartment: map['apartment'],
      instructions: map['instructions'],
      phone: map['phone'] ?? '',
      isDefault: map['isDefault'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create from DocumentSnapshot
  factory AddressModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return AddressModel.fromMap(data);
  }

  // Copy with
  AddressModel copyWith({
    String? addressId,
    String? customerId,
    String? label,
    String? fullAddress,
    GeoPoint? location,
    String? building,
    String? floor,
    String? apartment,
    String? instructions,
    String? phone,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return AddressModel(
      addressId: addressId ?? this.addressId,
      customerId: customerId ?? this.customerId,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      location: location ?? this.location,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      apartment: apartment ?? this.apartment,
      instructions: instructions ?? this.instructions,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Helper methods
  String get displayLabel {
    switch (label) {
      case 'Home':
        return '🏠 المنزل';
      case 'Work':
        return '💼 العمل';
      default:
        return '📍 آخر';
    }
  }

  String get fullDisplayAddress {
    final parts = <String>[];
    parts.add(fullAddress);

    if (building != null && building!.isNotEmpty) {
      parts.add('مبنى: $building');
    }
    if (floor != null && floor!.isNotEmpty) {
      parts.add('الطابق: $floor');
    }
    if (apartment != null && apartment!.isNotEmpty) {
      parts.add('شقة: $apartment');
    }

    return parts.join(' | ');
  }

  @override
  String toString() {
    return 'AddressModel(addressId: $addressId, label: $label, fullAddress: $fullAddress)';
  }
}
