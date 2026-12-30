String hashDemoPassword(String password) {
  var hash = 0x811C9DC5;
  for (final code in password.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
