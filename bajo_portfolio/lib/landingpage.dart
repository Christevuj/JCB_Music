import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

import 'favorites.dart'; // ⬅️ Import Favorites page
import 'aboutme.dart'; // ⬅️ Import AboutMe page

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final AudioPlayer _player = AudioPlayer();

  List<DeezerTrack> _tracks = [];
  bool _loading = false;
  String? _error;
  Timer? _debounce;
  String? _playingTrackId;
  String _selectedTab = "Latest"; // default tab

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) => setState(() => _playingTrackId = null));
    _fetchChart(sort: "Latest");
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _fetchChart({String sort = "Latest"}) async {
    setState(() {
      _loading = true;
      _error = null;
      _selectedTab = sort;
    });

    try {
      final url = Uri.parse("https://api.deezer.com/chart/0/tracks");
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final List list = (json['data'] ?? []) as List;
        List<DeezerTrack> fetched =
            list.map((e) => DeezerTrack.fromJson(e)).toList();

        if (sort == "Oldest") {
          fetched = fetched.reversed.toList();
        }

        setState(() {
          _tracks = fetched;
          _loading = false;
        });
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to load chart: $e';
        _loading = false;
      });
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      return _fetchChart(sort: _selectedTab);
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url = Uri.parse(
          'https://api.deezer.com/search?q=${Uri.encodeComponent(query)}');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final List list = (json['data'] ?? []) as List;
        setState(() {
          _tracks = list.map((e) => DeezerTrack.fromJson(e)).toList();
          _loading = false;
        });
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'Search failed: $e';
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(value));
  }

  Future<void> _togglePreview(DeezerTrack t) async {
    try {
      if (_playingTrackId == t.id) {
        await _player.pause();
        setState(() => _playingTrackId = null);
        return;
      }
      await _player.stop();
      if (t.previewUrl == null || t.previewUrl!.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No preview available for this track')),
          );
        }
        return;
      }
      await _player.play(UrlSource(t.previewUrl!));
      setState(() => _playingTrackId = t.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not play preview: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // TOP SECTION (Profile + Background)
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/background2.png', fit: BoxFit.cover),
                Container(color: Colors.black.withOpacity(0.4)),

                // Profile info
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        CircleAvatar(
                          radius: 45,
                          backgroundImage: AssetImage('assets/profile.png'),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Juvenile Christen Bajo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        SizedBox(
                          width: 360,
                          child: Text(
                            'Passionate 4th-year IT student navigating the world of technology '
                            'with curiosity and creativity. Driven by innovation and eager to '
                            'turn ideas into reality.',
                            textAlign: TextAlign.left,
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Buttons
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _chipButton(
                          label: 'About Me',
                          bg: Colors.white,
                          fg: const Color(0xFFB441B7),
                          icon: Icons.person,
                          minWidth: 180,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AboutMe(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        _chipButton(
                          label: 'Favorites',
                          bg: const Color(0xFFB441B7),
                          fg: Colors.white,
                          icon: Icons.favorite,
                          minWidth: 180,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Favorites(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // BOTTOM SECTION (Music area)
          Expanded(
            flex: 5,
            child: Container(
              color: Colors.black,
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Search
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search',
                        hintStyle: const TextStyle(color: Colors.white70),
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.12),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Tabs
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          onTap: () => _fetchChart(sort: "Latest"),
                          child: _TabText("Latest",
                              active: _selectedTab == "Latest"),
                        ),
                        GestureDetector(
                          onTap: () => _fetchChart(sort: "Popular"),
                          child: _TabText("Popular",
                              active: _selectedTab == "Popular"),
                        ),
                        GestureDetector(
                          onTap: () => _fetchChart(sort: "Oldest"),
                          child: _TabText("Oldest",
                              active: _selectedTab == "Oldest"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Music list
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24),
                                  child: Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style:
                                        const TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.only(top: 8, bottom: 24),
                                itemCount: _tracks.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(
                                        height: 0, color: Colors.white12),
                                itemBuilder: (context, i) {
                                  final t = _tracks[i];
                                  final isPlaying = _playingTrackId == t.id;
                                  return ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: t.albumCover != null
                                          ? Image.network(
                                              t.albumCover!,
                                              width: 48,
                                              height: 48,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(Icons.album,
                                                      color: Colors.white54),
                                            )
                                          : const Icon(Icons.album,
                                              color: Colors.white54),
                                    ),
                                    title: Text(
                                      t.title,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: Text(
                                      '${t.artist} • ${_mmss(t.durationSeconds)}',
                                      style: const TextStyle(
                                          color: Colors.white70),
                                    ),
                                    trailing: IconButton(
                                      icon: Icon(isPlaying
                                          ? Icons.pause_circle_filled
                                          : Icons.play_circle_fill),
                                      color: Colors.white,
                                      onPressed: () => _togglePreview(t),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _chipButton({
    required String label,
    required Color bg,
    required Color fg,
    IconData? icon,
    double minWidth = 120,
    VoidCallback? onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          constraints: BoxConstraints(minWidth: minWidth),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                    color: fg, fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _mmss(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(1, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class DeezerTrack {
  final String id;
  final String title;
  final String artist;
  final int durationSeconds;
  final String? albumCover;
  final String? previewUrl;

  DeezerTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.durationSeconds,
    required this.albumCover,
    required this.previewUrl,
  });

  factory DeezerTrack.fromJson(Map<String, dynamic> json) {
    return DeezerTrack(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '') as String,
      artist: (json['artist']?['name'] ?? '') as String,
      durationSeconds: (json['duration'] ?? 0) as int,
      albumCover:
          (json['album']?['cover_medium'] ?? json['album']?['cover']) as String?,
      previewUrl: (json['preview'] ?? '') as String?,
    );
  }
}

class _TabText extends StatelessWidget {
  final String text;
  final bool active;
  const _TabText(this.text, {this.active = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: active ? Colors.pinkAccent : Colors.white70,
        fontWeight: active ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
