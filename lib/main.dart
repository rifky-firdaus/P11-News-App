import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'home_page.dart';
import 'latihan83_offline/post_local_repository.dart';
import 'models/post.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive.
  await Hive.initFlutter();

  // Daftarkan adapter Post.
  Hive.registerAdapter(PostAdapter());

  // Buka Box untuk menyimpan post.
  await Hive.openBox<Post>(PostLocalRepository.boxName);

  // Buka Box metadata.
  await Hive.openBox(PostLocalRepository.metaBoxName);

  // Jalankan pembersihan cache sebelum aplikasi dimulai.
  await PostLocalRepository().evict();

  runApp(
    ProviderScope(retry: (retryCount, error) => null, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
    );
  }
}
