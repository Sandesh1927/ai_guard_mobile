import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const AiGuardApp());
}

class AiGuardApp extends StatelessWidget {
  const AiGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Guard',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  String result = '';

  final String backendUrl =
      'https://image-video-ai-guard-1.onrender.com';

  Future<void> pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    var request =
        http.MultipartRequest('POST', Uri.parse('$backendUrl/detect/image'));
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    var response = await request.send();
    final text = await response.stream.bytesToString();

    setState(() => result = text);
  }

  Future<void> pickVideo() async {
    final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null) return;

    var request =
        http.MultipartRequest('POST', Uri.parse('$backendUrl/detect/video'));
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    var response = await request.send();
    final text = await response.stream.bytesToString();

    setState(() => result = text);
  }

  Future<void> scanSms() async {
    var response = await http.post(
      Uri.parse('$backendUrl/detect/sms'),
      headers: {'Content-Type': 'application/json'},
      body: '{"text":"You won ₹50,000 click link now"}',
    );

    setState(() => result = response.body);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Guard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: pickImage,
              child: const Text('Scan Image'),
            ),
            ElevatedButton(
              onPressed: pickVideo,
              child: const Text('Scan Video'),
            ),
            ElevatedButton(
              onPressed: scanSms,
              child: const Text('Scan SMS'),
            ),
            const SizedBox(height: 20),
            Text(
              result,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
