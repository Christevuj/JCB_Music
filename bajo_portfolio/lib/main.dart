import 'package:flutter/material.dart';
import 'splashscreen.dart';
import 'deezer_api.dart'; // 👈 Import the API

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deezer Flutter Demo',
      debugShowCheckedModeBanner: false, // 👈 removes the debug banner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const MyHomePage(title: 'Deezer Music Search'),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<dynamic> _tracks = [];
  bool _loading = false;
  final TextEditingController _controller = TextEditingController();

  Future<void> _searchMusic(String query) async {
    setState(() {
      _loading = true;
    });
    try {
      final results = await DeezerApi.searchTracks(query);
      setState(() {
        _tracks = results;
      });
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search box
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Search songs or artists...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      _searchMusic(_controller.text);
                    }
                  },
                  child: const Text("Search"),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Show loading
            if (_loading) const CircularProgressIndicator(),

            // Results list
            Expanded(
              child: ListView.builder(
                itemCount: _tracks.length,
                itemBuilder: (context, index) {
                  final track = _tracks[index];
                  return ListTile(
                    leading: Image.network(
                      track['album']['cover_small'],
                      width: 50,
                      height: 50,
                    ),
                    title: Text(track['title']),
                    subtitle: Text(track['artist']['name']),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () {
                        // Deezer provides a preview link
                        debugPrint("Preview: ${track['preview']}");
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
