class Contact {
  const Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    this.email,
    this.isFavorite = false,
    this.createdAt,
    this.updatedAt,
    this.photoData,
  });

  final int? id;
  final String nom;
  final String prenom;
  final String telephone;
  final String? email;
  final bool isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? photoData;

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      telephone: json['telephone'] as String,
      email: json['email'] as String?,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'nom': nom,
    'prenom': prenom,
    'telephone': telephone,
    'email': email,
    'is_favorite': isFavorite,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
  };

  Contact copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? telephone,
    String? email,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? photoData,
    bool clearPhotoData = false,
  }) {
    return Contact(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      telephone: telephone ?? this.telephone,
      email: email ?? this.email,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoData: clearPhotoData ? null : photoData ?? this.photoData,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) {
      return value.isUtc ? value : _asUtc(value);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed == null) return null;
      final hasTimezone = RegExp(
        r'(?:Z|[+-]\d{2}:?\d{2})$',
        caseSensitive: false,
      ).hasMatch(value);
      return hasTimezone ? parsed.toUtc() : _asUtc(parsed);
    }
    return null;
  }

  static DateTime _asUtc(DateTime value) => DateTime.utc(
    value.year,
    value.month,
    value.day,
    value.hour,
    value.minute,
    value.second,
    value.millisecond,
    value.microsecond,
  );
}
