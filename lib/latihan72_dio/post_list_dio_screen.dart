import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/error_view.dart';
import '../widgets/post_card.dart';
import 'post_detail_dio_screen.dart';
import 'post_form_screen.dart';
import 'post_providers.dart';

class PostListDioScreen extends ConsumerWidget {
  const PostListDioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(postListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Latihan 7.2 Dio + Riverpod')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PostFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          pesan: '$e',
          onRetry: () => ref.invalidate(postListProvider),
        ),
        data: (posts) => RefreshIndicator(
          onRefresh: () async {
            try {
              ref.invalidate(postListProvider);
              await ref.read(postListProvider.future);
            } catch (_) {}
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: posts.length,
            itemBuilder: (context, i) => PostCard(
              post: posts[i],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostDetailDioScreen(post: posts[i]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}