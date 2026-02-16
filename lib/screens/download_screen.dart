import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../core/network/api_client.dart';
import '../core/network/api_error.dart';

/// Скачивание файла с отображением прогресса (onReceiveProgress) и отменой при dispose.
class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  CancelToken? _cancelToken;
  bool _loading = false;
  double _progress = 0.0;
  String? _error;
  String? _savedPath;

  @override
  void dispose() {
    _cancelToken?.cancel('Screen disposed');
    super.dispose();
  }

  Future<void> _download() async {
    _cancelToken = CancelToken();
    setState(() {
      _loading = true;
      _error = null;
      _savedPath = null;
      _progress = 0;
    });

    try {
      final dir = await getApplicationDocumentsDirectory();
      final savePath = '${dir.path}/downloaded_image.jpg';

      await apiClient.download(
        'https://picsum.photos/1200/800',
        savePath: savePath,
        cancelToken: _cancelToken,
        onReceiveProgress: (received, total) {
          if (mounted && total > 0) {
            setState(() => _progress = received / total);
          }
        },
      );

      if (mounted) {
        setState(() {
          _loading = false;
          _savedPath = savePath;
        });
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) return;
      if (mounted) {
        setState(() {
          _loading = false;
          _error = ApiError.userMessage(e);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Скачивание с прогрессом'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_loading) ...[
                Text('Загрузка: ${(_progress * 100).toStringAsFixed(0)}%'),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _progress),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download),
                  label: const Text('Скачать изображение'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              if (_savedPath != null) ...[
                const SizedBox(height: 16),
                Text('Сохранено: $_savedPath', style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
