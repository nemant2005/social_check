enum ChannelStatus {
  active,
  inactive;

  static ChannelStatus fromName(String? value) {
    for (final s in ChannelStatus.values) {
      if (s.name == value) return s;
    }
    return ChannelStatus.inactive;
  }
}