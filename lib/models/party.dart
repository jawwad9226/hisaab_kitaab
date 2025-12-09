class Party {
  final int? id;
  final String name;
  final String? phone;
  final String? businessName;
  final String? address;
  final String category; // Supplier, Vendor, Customer, Other
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final int syncStatus; // 0: pending, 1: synced

  Party({
    this.id,
    required this.name,
    this.phone,
    this.businessName,
    this.address,
    this.category = 'Other',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
    this.syncStatus = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Party copyWith({
    int? id,
    String? name,
    String? phone,
    String? businessName,
    String? address,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    int? syncStatus,
  }) {
    return Party(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      businessName: businessName ?? this.businessName,
      address: address ?? this.address,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'business_name': businessName,
      'address': address,
      'category': category,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'sync_status': syncStatus,
    };
  }

  factory Party.fromMap(Map<String, dynamic> map) {
    return Party(
      id: map['id'],
      name: map['name'] ?? '',
      phone: map['phone'],
      businessName: map['business_name'],
      address: map['address'],
      category: map['category'] ?? 'Other',
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updated_at'] ?? DateTime.now().toIso8601String()),
      isDeleted: (map['is_deleted'] ?? 0) == 1,
      syncStatus: map['sync_status'] ?? 0,
    );
  }
}
