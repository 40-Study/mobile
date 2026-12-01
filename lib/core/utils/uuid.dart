final _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Id backend (user, hội thoại, buổi học…) là UUID.
bool isUuid(String? raw) => raw != null && _uuid.hasMatch(raw.trim());
