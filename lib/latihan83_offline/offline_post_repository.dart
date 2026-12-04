
import '../core/api_exception.dart';
import '../latihan72_dio/post_repository.dart';
import '../models/post.dart';
import 'post_local_repository.dart';

class PostsResult {
  const PostsResult({
    required this.posts,
    required this.dariCache,
    this.updatedAt,
    this.pesanError,
  });

  final List<Post> posts;
  final bool dariCache;
  final DateTime? updatedAt;
  final String? pesanError;
}

class OfflinePostRepository {
  OfflinePostRepository({
    required this.local,
    required this.remote,
  });

  final PostLocalRepository local;
  final PostRepository remote;

  Stream<PostsResult> watchPosts() async* {
    // 1. Tampilkan cache terlebih dahulu.
    final cached = local.getAll();

    if (cached.isNotEmpty) {
      yield PostsResult(
        posts: cached,
        dariCache: true,
        updatedAt: local.lastUpdated,
      );
    }

    try {
      // 2. Ambil data terbaru dari API.
      final fresh = await remote.getPosts();

      // 3. Simpan hasil API ke Hive.
      await local.saveAll(fresh);

      // 4. Tampilkan data terbaru.
      yield PostsResult(
        posts: local.getAll(),
        dariCache: false,
        updatedAt: local.lastUpdated,
      );
    } on ApiException catch (e) {
      // Jika tidak ada cache, teruskan error.
      if (cached.isEmpty) rethrow;

      // Jika cache tersedia, tetap tampilkan cache.
      yield PostsResult(
        posts: cached,
        dariCache: true,
        updatedAt: local.lastUpdated,
        pesanError: e.message,
      );
    }
  }
}
