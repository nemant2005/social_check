enum PlatformType {
  instagram,
  youtube,
  facebook,
  x,
  whatsapp,
  linkedin,
  telegram,
  reddit;

  /// Parses the value stored in Firestore (`platform` field). Null if unknown.
  static PlatformType? fromName(String? value) {
    for (final p in PlatformType.values) {
      if (p.name == value) return p;
    }
    return null;
  }
}