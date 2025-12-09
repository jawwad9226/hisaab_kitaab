class Transaction {
  final int? id;
  final int partyId;
  final String type; // 'credit' or 'payment'
  final double amount;
  final DateTime date;
  final String? description;
  final String? paymentMethod; // cash, upi, cheque, bank
  final String? category;
  final String? photoPath;
  final String? photoCloudUrl;
  final double? balanceAfter;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final int syncStatus; // 0: pending, 1: synced

  Transaction({
    this.id,
    required this.partyId,
    required this.type,
    required this.amount,
    required this.date,
    this.description,
    this.paymentMethod,
    this.category,
    this.photoPath,
    this.photoCloudUrl,
    this.balanceAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isDeleted = false,
    this.syncStatus = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Transaction copyWith({
    int? id,
    int? partyId,
    String? type,
    double? amount,
    DateTime? date,
    String? description,
    String? paymentMethod,
    String? category,
    String? photoPath,
    String? photoCloudUrl,
    double? balanceAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    int? syncStatus,
  }) {
    return Transaction(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      category: category ?? this.category,
      photoPath: photoPath ?? this.photoPath,
      photoCloudUrl: photoCloudUrl ?? this.photoCloudUrl,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'party_id': partyId,
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'payment_method': paymentMethod,
      'category': category,
      'photo_path': photoPath,
      'photo_cloud_url': photoCloudUrl,
      'balance_after': balanceAfter,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
      'sync_status': syncStatus,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      partyId: map['party_id'] ?? 0,
      type: map['type'] ?? 'credit',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      description: map['description'],
      paymentMethod: map['payment_method'],
      category: map['category'],
      photoPath: map['photo_path'],
      photoCloudUrl: map['photo_cloud_url'],
      balanceAfter: (map['balance_after'] ?? 0.0).toDouble(),
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updated_at'] ?? DateTime.now().toIso8601String()),
      isDeleted: (map['is_deleted'] ?? 0) == 1,
      syncStatus: map['sync_status'] ?? 0,
    );
  }
}
