import 'package:flutter/material.dart';

import 'screens/data_screen.dart';
import 'screens/download_screen.dart';
import 'screens/upload_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dio Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dio: запросы и отмена'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Tile(
            title: 'Запрос с отменой при уходе',
            subtitle: 'CancelToken в dispose, индикатор загрузки, обработка ошибок',
            icon: Icons.http,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DataScreen()),
            ),
          ),
          _Tile(
            title: 'Загрузка файла (upload)',
            subtitle: 'onSendProgress + onReceiveProgress',
            icon: Icons.upload_file,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UploadScreen()),
            ),
          ),
          _Tile(
            title: 'Скачивание с прогрессом',
            subtitle: 'onReceiveProgress при загрузке файла',
            icon: Icons.download,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DownloadScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}
