import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Replace with your actual LandingPage class
import 'landingpage.dart';

class AboutMe extends StatefulWidget {
  const AboutMe({super.key});

  @override
  State<AboutMe> createState() => _AboutMeState();
}

class _AboutMeState extends State<AboutMe> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  final List<Map<String, dynamic>> _projects = [
    {
      "title": "Project #13",
      "date": "Last update 2022.04.23 05:45",
      "icon": Icons.analytics,
      "color": const Color(0xFF4A90E2),
    },
    {
      "title": "Type beats",
      "date": "Last update 2022.04.22 12:35",
      "icon": Icons.music_note,
      "color": const Color(0xFFE74C3C),
    },
    {
      "title": "Stream beats try",
      "date": "Last update 2022.10.12 01:32",
      "icon": Icons.play_circle_filled,
      "color": const Color(0xFF9B59B6),
    },
    {
      "title": "Project #12",
      "date": "Last update 2022.05.21 00:55",
      "icon": Icons.bar_chart,
      "color": const Color(0xFF9B59B6),
    },
    {
      "title": "Project #11",
      "date": "Last update 2022.02.17 13:45",
      "icon": Icons.trending_up,
      "color": const Color(0xFF2ECC71),
    },
  ];

  // Open external links (with emulator-safe fallback)
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);

    try {
      // Try external browser first
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        // Fallback to in-app webview if no browser found
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      }
    } catch (e) {
      debugPrint("Could not launch $url: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProjects = _projects
        .where((p) => p["title"]!.toLowerCase().contains(_searchText))
        .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Back button
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LandingPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                const Text(
                  "Skills",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // Skills Section
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "• UI/UX design with Figma",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  Text(
                    "• Logo creation and photo editing with Photoshop",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  Text(
                    "• Image editing using Photopea",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  Text(
                    "• Familiarity with digital design and multimedia tools",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),

            // Contact Information
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.code, color: Colors.white, size: 30),
                    tooltip: "GitHub",
                    onPressed: () =>
                        _launchUrl("https://github.com/Christevuj"),
                  ),
                  IconButton(
                    icon: const Icon(Icons.work, color: Colors.white, size: 30),
                    tooltip: "LinkedIn",
                    onPressed: () =>
                        _launchUrl("https://www.linkedin.com/in/christevuj/"),
                  ),
                  IconButton(
                    icon: const Icon(Icons.people, color: Colors.white, size: 30),
                    tooltip: "Facebook",
                    onPressed: () => _launchUrl(
                      "https://www.facebook.com/juvenile.christen.lanticse.bajo.ii/?viewas=100000686899395",
                    ),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search",
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.white10,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Project List
            Expanded(
              child: ListView.builder(
                itemCount: filteredProjects.length,
                itemBuilder: (context, index) {
                  final project = filteredProjects[index];
                  return ListTile(
                    leading: Icon(
                      project["icon"] as IconData,
                      color: project["color"] as Color,
                      size: 40,
                    ),
                    title: Text(
                      project["title"]!,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    subtitle: Text(
                      project["date"]!,
                      style: const TextStyle(color: Colors.white54),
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
