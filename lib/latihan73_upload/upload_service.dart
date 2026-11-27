import 'dart:io';
import 'package:dio/dio.dart';
import '../core/dio_error.dart';

class UploadService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.escuelajs.co/api/v1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<String> uploadFoto(
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    final namaFile = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: namaFile),
    });

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/files/upload',
        data: formData,
        onSendProgress: (terkirim, total) {
          if (total > 0) onProgress?.call(terkirim / total);
        },
      );
      return res.data!['location'] as String;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}