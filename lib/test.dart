import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

// void main() {
//   runApp(MaterialApp(home: BackgroundRemoverApp()));
// }
class BackgroundRemoverApp extends StatefulWidget {
  const BackgroundRemoverApp({super.key});

  @override
  State<BackgroundRemoverApp> createState() => _BackgroundRemoverAppState();
}

class _BackgroundRemoverAppState extends State<BackgroundRemoverApp> {
  File? _originalImage;
  File? _processedImage;
  Future<void> pickAndProcessImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _originalImage = File(picked.path));
    final result = await processImageWithSwift(picked.path);
    if (result != null) {
      setState(() => _processedImage = File(result));
    }
  }

  Future<void> pickAndProcessImage1() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked == null) return;
    setState(() => _originalImage = File(picked.path));
    final result = await processImageWithSwift(picked.path);
    if (result != null) {
      setState(() => _processedImage = File(result));
    }
  }

  Future<String?> processImageWithSwift(String imagePath) async {
    const channel = MethodChannel('bg_removal');
    final result = await channel.invokeMethod<String>('removeBackground', {
      'imagePath': imagePath,
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('iOS Background Remover')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: pickAndProcessImage,
                child: const Text('Gallery'),
              ),
              ElevatedButton(
                onPressed: pickAndProcessImage1,
                child: const Text('Camera'),
              ),
            ],
          ),
          if (_originalImage != null)
            Column(
              children: [
                const Text("Original"),
                Image.file(_originalImage!),
              ],
            ),
          if (_processedImage != null)
            Column(
              children: [
                const Text("Background Removed"),
                Image.file(_processedImage!),
              ],
            ),
        ],
      ),
    );
  }
}
