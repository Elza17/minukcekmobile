import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/beverage_model.dart';

class SupabaseService {
  SupabaseService._();

  static bool _isReady = false;

  /// Dipanggil setelah [Supabase.initialize] berhasil.
  static void markReady() => _isReady = true;
  static bool get isReady => _isReady;

  static SupabaseClient get _client {
    if (!_isReady) {
      throw StateError('Supabase belum dikonfigurasi.');
    }
    return Supabase.instance.client;
  }

  static const String beveragesTable = 'beverages';
  static const String beritaTable = 'berita';
  static const String beritaBucket = 'berita';

  // =========================================================================
  // 1. REALTIME STREAMS
  // =========================================================================

  /// Realtime list of beverages ordered by [index].
  static Stream<List<Map<String, dynamic>>> beveragesStream() {
    if (!_isReady) {
      return Stream<List<Map<String, dynamic>>>.value(
        const <Map<String, dynamic>>[],
      );
    }
    return _client
        .from(beveragesTable)
        .stream(primaryKey: ['id'])
        .order('index');
  }

  /// Realtime list of news ordered by release time (newest first).
  static Stream<List<Map<String, dynamic>>> beritaStream({int? limit}) {
    if (!_isReady) {
      return Stream<List<Map<String, dynamic>>>.value(
        const <Map<String, dynamic>>[],
      );
    }

    var query = _client
        .from(beritaTable)
        .stream(primaryKey: ['id'])
        .order('waktu_rilis', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }
    return query;
  }

  /// Public URL foto berita dari Supabase Storage bucket [beritaBucket].
  /// File di bucket dinamai berita_1.png, berita_2.png, dst.
  static String beritaImageUrl(int index) {
    if (!_isReady) return '';
    return _client.storage
        .from(beritaBucket)
        .getPublicUrl('berita_${index + 1}.png');
  }

  // =========================================================================
  // 2. ONE-OFF QUERIES
  // =========================================================================

  static Future<BeverageModel?> getBeverageByName(String queryName) async {
    if (!_isReady) return null;
    try {
      final row = await _client
          .from(beveragesTable)
          .select()
          .eq('name', queryName)
          .maybeSingle();

      if (row == null) return null;
      return BeverageModel.fromMap(row);
    } catch (e) {
      debugPrint('ERROR SUPABASE: $e');
      return null;
    }
  }

  static Future<List<BeverageModel>> getPopularBeverages() async {
    if (!_isReady) return [];
    try {
      final rows = await _client
          .from(beveragesTable)
          .select()
          .eq('is_popular', true);

      return rows.map(BeverageModel.fromMap).toList();
    } catch (e) {
      debugPrint('Error fetching popular beverages: $e');
      return [];
    }
  }

  static Future<List<BeverageModel>> getBeveragesByGrade(String grade) async {
    if (!_isReady) return [];
    try {
      final rows = await _client
          .from(beveragesTable)
          .select()
          .eq('health_grade', grade);

      return rows.map(BeverageModel.fromMap).toList();
    } catch (e) {
      debugPrint('Error fetching beverages by grade ($grade): $e');
      return [];
    }
  }
}
