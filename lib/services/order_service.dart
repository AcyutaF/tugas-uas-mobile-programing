import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';

/// Penyimpanan lokal untuk riwayat simulasi yang tidak bersifat sensitif.
class OrderService {
  static const storageKey = 'faastore_simulation_history_v1';

  Future<List<SimulationOrder>> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final rows = prefs.getStringList(storageKey) ?? [];
    return rows.map((row) => SimulationOrder.fromJson(
      jsonDecode(row) as Map<String, dynamic>,
    )).toList();
  }

  Future<void> save(SimulationOrder order) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final rows = prefs.getStringList(storageKey) ?? [];
    final updated = [jsonEncode(order.toJson()), ...rows];
    if (!await prefs.setStringList(storageKey, updated)) {
      throw StateError('Riwayat tidak berhasil disimpan.');
    }
  }
}
