class Photo {
  final int? id;
  final int transactionId;
  final String localPath;
  final String? cloudUrl;
  final int? fileSize;
  final bool uploaded;
  final DateTime createdAt;

  Photo({
    this.id,
    required this.transactionId,
    required this.localPath,
    this.cloudUrl,
    this.fileSize,
    this.uploaded = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'local_path': localPath,
      'cloud_url': cloudUrl,
      'file_size': fileSize,
      'uploaded': uploaded ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Photo.fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map['id'],
      transactionId: map['transaction_id'] ?? 0,
      localPath: map['local_path'] ?? '',
      cloudUrl: map['cloud_url'],
      fileSize: map['file_size'],
      uploaded: (map['uploaded'] ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
