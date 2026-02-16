import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/network/api_error.dart';

/// Страница с запросом данных: отмена при dispose, индикатор загрузки, показ ошибок.
class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  CancelToken? _cancelToken;
  bool _loading = false;
  String? _error;
  dynamic _data;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _cancelToken?.cancel('Screen disposed');
    super.dispose();
  }

  Future<void> _loadData() async {
    _cancelToken = CancelToken();
    setState(() {
      _loading = true;
      _error = null;
      _data = null;
    });

    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        '/posts/1',
        cancelToken: _cancelToken,
      );
      if (mounted) {
        setState(() {
          _loading = false;
          _data = response.data;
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
        title: const Text('Запрос с отменой'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _buildBody(),
        ),
      ),
      floatingActionButton: _loading
          ? null
          : FloatingActionButton(
              onPressed: _loadData,
              child: const Icon(Icons.refresh),
            ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Загрузка...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      );
    }

    if (_error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 16),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      );
    }

    if (_data != null) {
      return SingleChildScrollView(
        child: Text(
          _data.toString(),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
