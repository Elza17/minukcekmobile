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
  // 0. SHARED HELPERS
  // =========================================================================

  /// Nama minuman yang dipakai secara konsisten di seluruh aplikasi.
  ///
  /// Prioritaskan kolom `display_name` (nama pendek untuk kartu), lalu jatuh
  /// ke kolom `name` (nama lengkap). Dengan begitu minuman tetap tampil di
  /// beranda walaupun hanya salah satu kolom yang terisi di Supabase.
  static String beverageName(Map<String, dynamic> data) {
    final display = (data['display_name'] ?? '').toString().trim();
    if (display.isNotEmpty) return display;
    return (data['name'] ?? '').toString().trim();
  }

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

  /// Aset banner bawaan yang dibundel bersama aplikasi, dipetakan dari nama
  /// file di Supabase Storage. Dipakai agar tiap berita selalu menampilkan
  /// foto yang berbeda, termasuk ketika file di Storage masih terduplikasi.
  static const Map<String, String> _beritaAssetByFileName = {
    'berita_1.png': 'assets/images/berita/berita_1.png',
    'berita_2.png': 'assets/images/berita/berita_2.png',
    'berita_3.png': 'assets/images/berita/berita_3.png',
  };

  static const List<String> _beritaAssetByIndex = [
    'assets/images/berita/berita_1.png',
    'assets/images/berita/berita_2.png',
    'assets/images/berita/berita_3.png',
  ];

  /// Resolusi gambar banner berita.
  ///
  /// Prioritas:
  /// 1. Aset lokal yang cocok dengan nama file bawaan (`berita_1/2/3.png`)
  ///    agar ketiga banner selalu berbeda dan tidak ikut terduplikasi.
  /// 2. `image_url` kustom dari database (URL lain di luar file bawaan).
  /// 3. Aset lokal berdasarkan urutan tampil.
  /// 4. URL publik Supabase Storage.
  static String beritaImageUrl(int index, {Map<String, dynamic>? data}) {
    final remote = (data?['image_url'] ?? '').toString().trim();
    final fileName = remote.split('/').last;

    final mappedAsset = _beritaAssetByFileName[fileName];
    if (mappedAsset != null) return mappedAsset;
    if (remote.isNotEmpty) return remote;
    if (index >= 0 && index < _beritaAssetByIndex.length) {
      return _beritaAssetByIndex[index];
    }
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
      final byDisplayName = await _client
          .from(beveragesTable)
          .select()
          .eq('display_name', queryName)
          .maybeSingle();
      if (byDisplayName != null) return BeverageModel.fromMap(byDisplayName);

      final byName = await _client
          .from(beveragesTable)
          .select()
          .eq('name', queryName)
          .maybeSingle();

      if (byName == null) return null;
      return BeverageModel.fromMap(byName);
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
