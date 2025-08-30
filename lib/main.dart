import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(BrrittoPdfApp());

class BrrittoPdfApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Joy Volanath PDF Reader',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SubjectScreen(),
    );
  }
}

class SubjectScreen extends StatefulWidget {
  @override
  _SubjectScreenState createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  List subjects = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    //final String jsonString = await rootBundle.loadString('assets/jsons/pdfs.json');
    final String jsonString = await rootBundle.loadString('assets/jsons/subject_structure.json');
    final data = json.decode(jsonString);
    setState(() {
      subjects = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('Subjects')),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 3 / 2,
        ),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SectionScreen(subject: subject)),
            ),
            child: Card(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  Text(subject['subject_name'], textAlign: TextAlign.center,  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SectionScreen extends StatelessWidget {
  final Map subject;

  SectionScreen({required this.subject});

  @override
  Widget build(BuildContext context) {
    final sections = subject['sections'] as List;

    return Scaffold(
      appBar: AppBar(title: Text(subject['subject_name'])),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 3 / 2,
        ),
        itemCount: sections.length,
        itemBuilder: (context, index) {
          final section = sections[index];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CategoryScreen(section: section)),
            ),
            child: Card(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  Text(section['section_name'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CategoryScreen extends StatelessWidget {
  final Map section;

  CategoryScreen({required this.section});

  Future<void> openOrDownload(Map file, BuildContext context, categoryName) async {
    final id = file['id'];
    final url = file['url'];
    final dir = await getApplicationDocumentsDirectory();
    final path = "${dir.path}/$id.pdf";
    final exists = File(path).existsSync();

    if (!exists) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      try {
        await Dio().download(url, path);
        Navigator.pop(context);
        Navigator.push(
          context,
          //MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path, title: file['title'])),
          MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path, title: categoryName)),
        );
      } catch (e) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          //SnackBar(content: Text('Download failed: $e')),
          const SnackBar(content: Text('Download failed: File does not exist')),
        );
      }
    } else {
      Navigator.push(
        context,
        //MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path, title: file['title'])),
        MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path, title: categoryName)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = section['categories'] as List;

    return Scaffold(
      appBar: AppBar(title: Text(section['section_name'])),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final files = category['files'] as List;

          return ListTile(
            title: Text(category['category_name']),
            trailing: const Icon(Icons.picture_as_pdf),
            onTap: () => openOrDownload(files[0], context, category['category_name']),
          );
        },
      ),
    );
  }
}

class PdfViewerScreen extends StatelessWidget {
  final String filePath;
  final String title;

  PdfViewerScreen({required this.filePath, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PDFView(filePath: filePath),
    );
  }
}





