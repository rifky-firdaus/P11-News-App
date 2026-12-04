import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:news_app/latihan83_offline/post_local_repository.dart';
import 'package:news_app/models/post.dart';

void main() {
  late Directory tempDir;
  late PostLocalRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('news-app-evict-');
    Hive.init(tempDir.path);
    Hive.registerAdapter(PostAdapter());
    await Hive.openBox<Post>(PostLocalRepository.boxName);
    await Hive.openBox(PostLocalRepository.metaBoxName);
    repository = PostLocalRepository();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('removes expired non-favorites but keeps favorites', () async {
    await repository.saveAll([_post(1), _post(2), _post(3)]);
    await repository.toggleFavorite(2);
    await Hive.box(PostLocalRepository.metaBoxName).put(
      'posts_updated_at',
      DateTime.now().subtract(const Duration(days: 8)).toIso8601String(),
    );

    await repository.evict();

    expect(repository.getAll().map((post) => post.id), [2]);
  });

  test(
    'keeps at most maxItems, preserving favorites and oldest ID order',
    () async {
      await repository.saveAll(List.generate(105, (index) => _post(index + 1)));
      await repository.toggleFavorite(1);
      await repository.toggleFavorite(3);

      await repository.evict(maxItems: 100);

      final posts = repository.getAll();
      expect(posts, hasLength(100));
      expect(posts.take(2).map((post) => post.id), [1, 3]);
      expect(posts[2].id, 8);
    },
  );
}

Post _post(int id) =>
    Post(id: id, userId: 1, title: 'Post $id', body: 'Body $id');
