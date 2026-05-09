import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  final String apiUrl = "https://69fe19ea8c70b15fa3ca375a.mockapi.io/assignments"; //Api

  Future<List<dynamic>> fetchAssignments() async {
    final response = await http.get(Uri.parse(apiUrl));
    return response.statusCode == 200 ? jsonDecode(response.body) : throw Exception("Gagal");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Adsty Classroom KW"), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [_tabItem("Stream", 0), _tabItem("Classwork", 1)],
          ),
          Expanded(child: selectedTab == 0 ? _buildStream() : _buildClasswork()),
        ],
      ),
    );
  }

  Widget _tabItem(String title, int index) {
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: selectedTab == index ? Colors.green : Colors.transparent, width: 3))),
        child: Text(title, style: TextStyle(color: selectedTab == index ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStream() {
    return FutureBuilder<List<dynamic>>(
      future: fetchAssignments(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return const Center(child: Text("Gagal memuat data API"));
        final data = snapshot.data!;
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.assignment, color: Colors.white)),
              title: Text(data[index]['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Oleh: ${data[index]['author']}"),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(item: data[index]))),
            ),
          ),
        );
      },
    );
  }

  // Halaman Classwork 
  Widget _buildClasswork() {
    final List<String> topics = ["Pengenalan SI", "Siklus Hidup Pengembangan (SDLC)", "Basis Data Relasional", "UI/UX Design"];
    return ListView.builder(
      itemCount: topics.length,
      itemBuilder: (context, index) => ListTile(
        leading: const Icon(Icons.folder, color: Colors.orange),
        title: Text(topics[index]),
        subtitle: const Text("Materi PDF & Video"),
        trailing: const Icon(Icons.download_done),
      ),
    );
  }
}

// HALAMAN DETAIL (Di sini tombol upload berada)
class DetailPage extends StatelessWidget {
  final dynamic item;
  const DetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Tugas")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item['title'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 5),
            Text("Deadline: ${item['dueDate']}", style: const TextStyle(color: Colors.red)),
            const Divider(height: 30),
            const Text("Instruksi Tugas:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(item['desc'] ?? "Tidak ada deskripsi."),
            const Spacer(),
            // BUTTON JENIS 1: ElevatedButton untuk Upload
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text("UPLOAD JAWABAN"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => UploadFormPage(taskTitle: item['title']))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HALAMAN FORM INPUT (Validation & Post Simulation)
class UploadFormPage extends StatefulWidget {
  final String taskTitle;
  const UploadFormPage({super.key, required this.taskTitle});

  @override
  State<UploadFormPage> createState() => _UploadFormPageState();
}

class _UploadFormPageState extends State<UploadFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _linkController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kirim Tugas")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tugas: ${widget.taskTitle}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(labelText: "Link Tugas (Drive/GitHub)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.link)),
                validator: (value) => (value == null || !value.contains("http")) ? "Masukkan link valid (harus ada http)" : null,
              ),
              const SizedBox(height: 20),
              // OutlinedButton
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tugas Berhasil Dikirim!")));
                      Navigator.pop(context); // Kembali ke detail
                    }
                  },
                  child: const Text("KIRIM SEKARANG"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}