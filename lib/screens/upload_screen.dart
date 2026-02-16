import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/network/api_client.dart';
import '../core/network/api_error.dart';

/// Загрузка файла/изображения с прогрессом (onSendProgress при отправке, onReceiveProgress при ответе).
class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final ImagePicker _picker = ImagePicker();
  CancelToken? _cancelToken;
  bool _loading = false;
  double _sendProgress = 0.0;
  double _receiveProgress = 0.0;
  String? _error;
  String? _result;
  File? _selectedFile;

  @override
  void dispose() {
    _cancelToken?.cancel('Screen disposed');
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() {
        _selectedFile = File(file.path);
        _error = null;
        _result = null;
      });
    }
  }

  Future<void> _upload() async {
    if (_selectedFile == null) return;

    _cancelToken = CancelToken();
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
      _sendProgress = 0;
      _receiveProgress = 0;
    });

    try {
      // Пример: отправка на тестовый endpoint (jsonplaceholder не принимает файлы,
      // поэтому используем httpbin.org для демо или показываем только прогресс).
      await apiClient.uploadFile<Map<String, dynamic>>(
        'https://httpbin.org/post',
        filePath: _selectedFile!.path,
        fileField: 'file',
        cancelToken: _cancelToken,
        onSendProgress: (sent, total) {
          if (mounted && total > 0) {
            setState(() => _sendProgress = sent / total);
          }
        },
        onReceiveProgress: (received, total) {
          if (mounted && total > 0) {
            setState(() => _receiveProgress = received / total);
          }
        },
      );
      if (mounted) {
        setState(() {
          _loading = false;
          _result = 'Файл успешно отправлен';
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
        title: const Text('Загрузка файла'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_selectedFile != null)
                Text(
                  _selectedFile!.path.split('/').last,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                )
              else
                const Text('Выберите изображение'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loading ? null : _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text('Выбрать изображение'),
              ),
              if (_selectedFile != null) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _upload,
                  icon: const Icon(Icons.upload),
                  label: const Text('Загрузить'),
                ),
              ],
              if (_loading) ...[
                const SizedBox(height: 24),
                Text('Отправка: ${(_sendProgress * 100).toStringAsFixed(0)}%'),
                LinearProgressIndicator(value: _sendProgress),
                const SizedBox(height: 8),
                Text('Ответ: ${(_receiveProgress * 100).toStringAsFixed(0)}%'),
                LinearProgressIndicator(value: _receiveProgress),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              if (_result != null) ...[
                const SizedBox(height: 16),
                Text(_result!, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
