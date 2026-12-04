import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/post.dart';

class PostLocalRepository {
  static const boxName = 'posts';
  static const metaBoxName = 'meta';
  static const _kUpdatedAt = 'posts_updated_at';

  Box<Post> get _box => Hive.box<Post>(boxName);
  Box get _meta => Hive.box(metaBoxName);

  // Mengambil semua post.
  List<Post> getAll() =>
      _box.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  // Mengambil post favorit.
  List<Post> getFavorites() => getAll().where((p) => p.isFavorite).toList();

  // Menyimpan data API tanpa menghilangkan status favorit lama.
  Future<void> saveAll(List<Post> posts) async {
    final data = {
      for (final p in posts)
        p.id: p.copyWith(isFavorite: _box.get(p.id)?.isFavorite ?? false),
    };

    await _box.putAll(data);

    await _meta.put(_kUpdatedAt, DateTime.now().toIso8601String());
  }

  // Mengubah status favorit.
  Future<void> toggleFavorite(int id) async {
    final post = _box.get(id);

    if (post == null) return;

    await _box.put(id, post.copyWith(isFavorite: !post.isFavorite));
  }

  // Menghapus seluruh cache.
  Future<void> clearAll() async {
    await _box.clear();
    await _meta.delete(_kUpdatedAt);
  }

  // Waktu terakhir data diperbarui.
  DateTime? get lastUpdated {
    final raw = _meta.get(_kUpdatedAt) as String?;

    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// Hapus cache lama (> 7 hari) dan batasi maksimal 100 post.
  Future<void> evict({
    Duration maxAge = const Duration(days: 7),
    int maxItems = 100,
  }) async {
    final updated = lastUpdated;
    final kedaluwarsa =
        updated != null && DateTime.now().difference(updated) > maxAge;
    final posts = getAll();
    final bukanFavorit = posts.where((p) => !p.isFavorite).toList();
    final jumlahFavorit = posts.length - bukanFavorit.length;

    if (kedaluwarsa) {
      await _box.deleteAll(bukanFavorit.map((p) => p.id));
      return;
    }

    final jumlahNonFavoritMaksimal = maxItems > jumlahFavorit
        ? maxItems - jumlahFavorit
        : 0;
    final kelebihan = bukanFavorit.length - jumlahNonFavoritMaksimal;

    if (kelebihan > 0) {
      // ID kecil dianggap paling lama.
      await _box.deleteAll(bukanFavorit.take(kelebihan).map((p) => p.id));
    }
  }

  // Mendengarkan perubahan data Hive.
  ValueListenable<Box<Post>> listenable({List<int>? keys}) =>
      _box.listenable(keys: keys);
}
