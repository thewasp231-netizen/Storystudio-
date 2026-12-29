import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

void main() => runApp(const StoryStudioApp());

class StoryStudioApp extends StatelessWidget {
  const StoryStudioApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Story Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent, brightness: Brightness.dark),
      ),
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
  final TextEditingController _storyCtrl = TextEditingController();
  bool _isWorking = false;
  String _status = "Story lakho ane Generate Video dabavo.";
  List<String> _scenes = [];
  List<String> _imagePaths = [];

  Future<void> _generateStoryAssets() async {
    final text = _storyCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _status = "Pehla story lakho!");
      return;
    }

    setState(() {
      _isWorking = true;
      _status = "Story ne scenes ma tode chhe...";
      _imagePaths.clear();
    });

    final rawScenes = text
        .split(RegExp(r'[\n.।!?]+'))
        .map((s) => s.trim())
        .where((s) => s.length > 5)
        .toList();

    _scenes = rawScenes.take(6).toList();
    final dir = await getApplicationDocumentsDirectory();

    for (int i = 0; i < _scenes.length; i++) {
      setState(() => _status = "Scene ${i + 1}/${_scenes.length} no AI photo bane chhe...");
      final prompt = Uri.encodeComponent(
        "Cinematic dark horror movie scene, moody fog, dramatic lighting, vertical 9:16, ultra realistic, no text: ${_scenes[i]}"
      );
      final url = "https://image.pollinations.ai/prompt/$prompt?width=720&height=1280&nologo=true&seed=${i + 101}";
      try {
        final res = await http.get(Uri.parse(url));
        if (res.statusCode == 200) {
          final file = File("${dir.path}/scene_${i + 1}.jpg");
          await file.writeAsBytes(res.bodyBytes);
          _imagePaths.add(file.path);
        }
      } catch (_) {}
    }

    setState(() {
      _isWorking = false;
      _status = _imagePaths.isNotEmpty
          ? "Ready! ${_imagePaths.length} AI scenes generate thai gaya chhe."
          : "Network error — fari try karo.";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Story Studio")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Tamari Story / Dialogues ahi paste karo:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _storyCtrl,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Ex: Amavas ni kali raat hati. Bhutiya haveli pase gadi bagdi gai...",
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _isWorking ? null : _generateStoryAssets,
              icon: const Icon(Icons.movie_creation),
              label: Text(_isWorking ? "Bani rahyu chhe..." : "Generate Video"),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
            const SizedBox(height: 14),
            Text(_status, style: const TextStyle(color: Colors.amberAccent)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: _imagePaths.length,
                itemBuilder: (_, i) => Image.file(File(_imagePaths[i]), fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
