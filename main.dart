import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'article_model.dart';

void main() => runApp(const NewsApp());

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const HeadlinesScreen(),
    );
  }
}

class HeadlinesScreen extends StatefulWidget {
  const HeadlinesScreen({super.key});
  @override
  State<HeadlinesScreen> createState() => _HeadlinesScreenState();
}

class _HeadlinesScreenState extends State<HeadlinesScreen> {
  List<Article> articles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    const apiKey = '7edc8480b9f542ad8e0863d05b64291a';
    const url =
        'https://newsapi.org/v2/top-headlines?country=us&apiKey=$apiKey';
    final prefs = await SharedPreferences.getInstance();

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        await prefs.setString('cached_news', response.body);
        final data = json.decode(response.body);
        setState(() {
          articles = (data['articles'] as List)
              .map((i) => Article.fromJson(i))
              .toList();
          isLoading = false;
        });
      }
    } catch (e) {
      final String? cachedData = prefs.getString('cached_news');
      if (cachedData != null) {
        final data = json.decode(cachedData);
        setState(() {
          articles = (data['articles'] as List)
              .map((i) => Article.fromJson(i))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("HEADLINES",
            style: GoogleFonts.robotoSlab(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : ListView.builder(
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final art = articles[index];
                // CRITICAL: InkWell makes the card clickable
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      print("Card tapped!"); // This will show in your terminal
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => DetailsScreen(article: art)),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 15),
                      height: 250,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: art.urlToImage != null
                                  ? Image.network(art.urlToImage!,
                                      fit: BoxFit.cover)
                                  : Container(color: Colors.grey[900]),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.9)
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(art.title,
                                      maxLines: 2,
                                      style: GoogleFonts.robotoSlab(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(art.source,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                      Text(art.publishedAt.split('T')[0],
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class DetailsScreen extends StatelessWidget {
  final Article article;
  const DetailsScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (article.urlToImage != null)
              Image.network(article.urlToImage!,
                  fit: BoxFit.cover, width: double.infinity, height: 300),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title,
                      style: GoogleFonts.robotoSlab(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  // This is where the DESCRIPTION shows up!
                  Text(
                    article.description ??
                        "No description provided by the source.",
                    style: GoogleFonts.robotoSlab(
                        fontSize: 16, color: Colors.white70, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
