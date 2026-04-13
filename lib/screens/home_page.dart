import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../services/fcm_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FCMService _fcmService = FCMService();

  String statusText = 'Waiting for a cloud message';
  String handlerUsed = 'None yet';
  String assetName = 'default';
  String rawData = '{}';

  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  Future<void> _setupFCM() async {
    await _fcmService.initialize(
      onData: (RemoteMessage message, String source) {
        final String newAsset = message.data['asset'] ?? 'default';
        final String newText =
            message.notification?.title ??
            message.data['message'] ??
            'Payload received';

        setState(() {
          statusText = newText;
          handlerUsed = source;
          assetName = newAsset;
          rawData = message.data.toString();
        });
      },
    );

    await _fcmService.getToken();
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = 'assets/images/$assetName.png';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Cloud Messaging'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              statusText,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Image.asset(
                  imagePath,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text(
                      'Image failed to load. Check asset file and pubspec.yaml.',
                      textAlign: TextAlign.center,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Handler used: $handlerUsed',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            Text(
              'Payload data: $rawData',
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}