import '../models/app_user.dart';

String displayNameFor(AppUser? user, String? email) {
  final name = user?.name.trim() ?? '';
  if (name.isNotEmpty) {
    return name.split(RegExp(r'\s+')).first;
  }

  final source = (email ?? '').trim();
  if (source.isNotEmpty) {
    final localPart = source.split('@').first.trim();
    if (localPart.isNotEmpty) {
      return localPart[0].toUpperCase() + localPart.substring(1);
    }
  }

  return 'Learner';
}

String profileInitialFor(AppUser? user, String? email) {
  final source = (user?.name.trim().isNotEmpty ?? false)
      ? user!.name.trim()
      : (email ?? '').trim();
  if (source.isEmpty) {
    return 'L';
  }
  return source[0].toUpperCase();
}
