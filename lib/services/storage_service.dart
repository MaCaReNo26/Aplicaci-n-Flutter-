import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hike_models.dart';

class StorageService {
  static const String _recordsKey = 'smart_hike_records_v1';

  Future<List<HikeRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recordsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => HikeRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRecord(HikeRecord record) async {
    final records = await loadRecords();
    records.insert(0, record);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _recordsKey,
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> clearRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recordsKey);
  }
}