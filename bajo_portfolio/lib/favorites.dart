import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'landingpage.dart'; // Ensure LandingPage exists

class Favorites extends StatefulWidget {
  const Favorites({super.key});

  @override
  State<Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends State<Favorites> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isLoading = true;

  List<dynamic> favoriteAlbums = [];
  List<dynamic> recentSongs = [];

  List<dynamic> filteredAlbums = [];
  List<dynamic> filteredSongs = [];

  String searchQuery = "";

  int? currentlyPlayingIndex; // track currently playing song index

  // Favorite artists/albums
  final List<String> favoriteQueries = [
    "Jungkook",
    "BTS",
    "Rex Orange County",
    "Bruno Mars",
    "OPM"
  ];

  @override
  void initState() {
    super.initState();
    fetchFavorites();

    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        currentlyPlayingIndex = null; // reset when song ends
      });
    });
  }

  Future<void> fetchFavorites() async {
    try {
      List<dynamic> albums = [];
      List<dynamic> recents = [];

      for (String query in favoriteQueries) {
        // Fetch albums
        final searchUrl =
            Uri.parse("https://api.deezer.com/search/album?q=$query");
        final res = await http.get(searchUrl);

        if (res.statusCode == 200) {
          final data = json.decode(res.body);
          if (data["data"] != null && data["data"].isNotEmpty) {
            albums.add(data["data"][0]); // Take first album for each query
          }
        }

        // Fetch tracks (take top 5 for each artist)
        final trackUrl =
            Uri.parse("https://api.deezer.com/search/track?q=$query");
        final trackRes = await http.get(trackUrl);

        if (trackRes.statusCode == 200) {
          final trackData = json.decode(trackRes.body);
          if (trackData["data"] != null && trackData["data"].isNotEmpty) {
            recents.addAll(trackData["data"].take(5).toList());
          }
        }
      }

      // Keep only 20 songs max
      recents = recents.take(20).toList();

      setState(() {
        favoriteAlbums = albums;
        recentSongs = recents;
        filteredAlbums = albums;
        filteredSongs = recents;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching favorites: $e");
    }
  }

  void filterResults(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      if (searchQuery.isEmpty) {
        filteredAlbums = favoriteAlbums;
        filteredSongs = recentSongs;
      } else {
        filteredAlbums = favoriteAlbums
            .where((album) =>
                album["title"].toString().toLowerCase().contains(searchQuery) ||
                album["artist"]["name"]
                    .toString()
                    .toLowerCase()
                    .contains(searchQuery))
            .toList();

        filteredSongs = recentSongs
            .where((song) =>
                song["title"].toString().toLowerCase().contains(searchQuery) ||
                song["artist"]["name"]
                    .toString()
                    .toLowerCase()
                    .contains(searchQuery))
            .toList();
      }
    });
  }

  Future<void> togglePlay(String previewUrl, int index) async {
    try {
      if (currentlyPlayingIndex == index) {
        await _audioPlayer.pause();
        setState(() {
          currentlyPlayingIndex = null;
        });
      } else {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(previewUrl));
        setState(() {
          currentlyPlayingIndex = index;
        });
      }
    } catch (e) {
      debugPrint("Error playing song: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LandingPage()),
            );
          },
        ),
        title: const Text("Favorites", style: TextStyle(color: Colors.white)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      onChanged: filterResults,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Search",
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.grey[900],
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.white),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  // Favorite Albums
                  if (filteredAlbums.isNotEmpty)
                    SizedBox(
                      height: 190,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: filteredAlbums.length,
                        itemBuilder: (context, index) {
                          final album = filteredAlbums[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AlbumTracksPage(
                                    artistName: album["artist"]["name"],
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(left: 12.0, right: 8.0),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      album["cover_medium"],
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    album["title"],
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    album["artist"]["name"],
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Recently Played",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),

                  // Recently Played Songs
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = filteredSongs[index];
                      final isPlaying = currentlyPlayingIndex == index;
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            song["album"]["cover_small"],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          song["title"],
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          song["artist"]["name"],
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                          ),
                          color: Colors.white,
                          onPressed: () {
                            if (song["preview"] != null &&
                                song["preview"].toString().isNotEmpty) {
                              togglePlay(song["preview"], index);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("No preview available")),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

// Album tracks page with its own search
class AlbumTracksPage extends StatefulWidget {
  final String artistName;
  const AlbumTracksPage({super.key, required this.artistName});

  @override
  State<AlbumTracksPage> createState() => _AlbumTracksPageState();
}

class _AlbumTracksPageState extends State<AlbumTracksPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isLoading = true;
  List<dynamic> songs = [];
  List<dynamic> filteredSongs = [];
  String searchQuery = "";
  int? currentlyPlayingIndex;

  @override
  void initState() {
    super.initState();
    fetchSongs();

    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        currentlyPlayingIndex = null;
      });
    });
  }

  Future<void> fetchSongs() async {
    try {
      final url = Uri.parse(
          "https://api.deezer.com/search/track?q=${Uri.encodeComponent(widget.artistName)}");
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          songs = data["data"] ?? [];
          filteredSongs = songs;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching songs: $e");
    }
  }

  void filterSongs(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      if (searchQuery.isEmpty) {
        filteredSongs = songs;
      } else {
        filteredSongs = songs
            .where((song) =>
                song["title"].toString().toLowerCase().contains(searchQuery) ||
                song["artist"]["name"]
                    .toString()
                    .toLowerCase()
                    .contains(searchQuery))
            .toList();
      }
    });
  }

  Future<void> togglePlay(String previewUrl, int index) async {
    try {
      if (currentlyPlayingIndex == index) {
        await _audioPlayer.pause();
        setState(() {
          currentlyPlayingIndex = null;
        });
      } else {
        await _audioPlayer.stop();
        await _audioPlayer.play(UrlSource(previewUrl));
        setState(() {
          currentlyPlayingIndex = index;
        });
      }
    } catch (e) {
      debugPrint("Error playing song: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(widget.artistName,
            style: const TextStyle(color: Colors.white)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
              children: [
                // Search bar inside album
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    onChanged: filterSongs,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Search songs...",
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.grey[900],
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // Songs list
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = filteredSongs[index];
                      final isPlaying = currentlyPlayingIndex == index;
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            song["album"]["cover_small"],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          song["title"],
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          song["artist"]["name"],
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isPlaying
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                          ),
                          color: Colors.white,
                          onPressed: () {
                            if (song["preview"] != null &&
                                song["preview"].toString().isNotEmpty) {
                              togglePlay(song["preview"], index);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("No preview available")),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
