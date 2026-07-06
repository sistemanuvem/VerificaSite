import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/monitored_link.dart';

/// Persists the list of monitored links using SharedPreferences.
///
/// SharedPreferences (rather than Hive) is used because it can be safely
/// opened independently from both the main UI isolate and the Android
/// foreground service isolate without file-lock conflicts.
class LinkRepository {
  static const String _key = 'monitored_links_v1';

  static Future<List<MonitoredLink>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MonitoredLink.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveAll(List<MonitoredLink> links) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(links.map((l) => l.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  static Future<void> upsert(MonitoredLink link) async {
    final links = await getAll();
    final idx = links.indexWhere((l) => l.id == link.id);
    if (idx >= 0) {
      links[idx] = link;
    } else {
      links.add(link);
    }
    await saveAll(links);
  }

  static Future<void> delete(String id) async {
    final links = await getAll();
    links.removeWhere((l) => l.id == id);
    await saveAll(links);
  }
}
