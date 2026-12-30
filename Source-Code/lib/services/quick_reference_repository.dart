import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/quick_reference_card.dart';

class QuickReferenceRepository {
  const QuickReferenceRepository();

  static const String assetPath = 'assets/content/quick_reference.json';

  Future<List<QuickReferenceCard>> loadCards() async {
    final data = await rootBundle.load(assetPath);
    final raw = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Quick reference content root must be a JSON object.',
      );
    }

    final rawCards = decoded['cards'];
    if (rawCards is! List) {
      throw const FormatException(
        'Quick reference content must include a cards list.',
      );
    }

    return rawCards
        .whereType<Map<String, dynamic>>()
        .map(QuickReferenceCard.fromJson)
        .where((card) => card.isValid)
        .toList();
  }
}
