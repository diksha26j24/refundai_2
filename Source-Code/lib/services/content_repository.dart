import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/refund_category.dart';

class ContentRepository {
  const ContentRepository();

  static const String assetPath = 'assets/content/refund_awareness.json';

  Future<List<RefundCategory>> loadCategories() async {
    final data = await rootBundle.load(assetPath);
    final raw = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Refund content root must be a JSON object.');
    }

    final rawCategories = decoded['categories'];
    if (rawCategories is! List) {
      throw const FormatException('Refund content must include a categories list.');
    }

    return rawCategories
        .whereType<Map<String, dynamic>>()
        .map(RefundCategory.fromJson)
        .where((category) => category.id.isNotEmpty)
        .toList();
  }
}
