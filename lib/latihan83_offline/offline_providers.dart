
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../latihan72_dio/post_providers.dart';
import 'connectivity_service.dart';
import 'offline_post_repository.dart';
import 'post_local_repository.dart';

// Repository lokal Hive.
final postLocalRepositoryProvider =
    Provider<PostLocalRepository>(
  (ref) => PostLocalRepository(),
);

// Repository gabungan API dan Hive.
final offlinePostRepositoryProvider =
    Provider<OfflinePostRepository>((ref) {
  return OfflinePostRepository(
    local: ref.watch(postLocalRepositoryProvider),
    remote: ref.watch(postRepositoryProvider),
  );
});

// Stream daftar post.
final postsStreamProvider =
    StreamProvider<PostsResult>((ref) {
  return ref
      .watch(offlinePostRepositoryProvider)
      .watchPosts();
});

// Stream status koneksi.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final service = ConnectivityService();

  yield await service.isConnected();

  yield* service.onConnectivityChanged;
});
