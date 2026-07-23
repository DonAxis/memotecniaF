import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/verb.dart';

class VerbRepository {
  Future<List<Verb>> loadVerbs() async {
    final raw = await rootBundle.loadString('assets/data/verbs.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['verbs'] as List)
        .map((e) => Verb.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
