
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _connectivity = Connectivity();

  // Mengecek koneksi saat ini.
  Future<bool> isConnected() async =>
      _isOnline(await _connectivity.checkConnectivity());

  // Memantau perubahan koneksi.
  Stream<bool> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
