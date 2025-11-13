import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const BarcodeFirestoreApp());
}

class BarcodeFirestoreApp extends StatelessWidget {
  const BarcodeFirestoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Barcode Scanner Firestore",
      debugShowCheckedModeBanner: false,
      home: const FirestorePage(),
    );
  }
}

class FirestorePage extends StatefulWidget {
  const FirestorePage({super.key});

  @override
  State<FirestorePage> createState() => _FirestorePageState();
}

class _FirestorePageState extends State<FirestorePage> {
  final TextEditingController _productController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();

  // Save data into Firestore just like the structure in the image
  Future<void> saveBarcodeData() async {
    if (_productController.text.isEmpty ||
        _barcodeController.text.isEmpty ||
        _statusController.text.isEmpty) return;

    await FirebaseFirestore.instance.collection("barcode_scanner").add({
      "productName": _productController.text,
      "barcode": _barcodeController.text,
      "status": _statusController.text,
      "timestamp": DateTime.now().toString(),
    });

    _productController.clear();
    _barcodeController.clear();
    _statusController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Barcode Scanner Application"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- INPUT FORM ----------------
            const Text(
              "Product Name",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            TextField(
              controller: _productController,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                hintText: "Enter product name",
              ),
            ),
            const SizedBox(height: 10),

            const Text(
              "Barcode",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            TextField(
              controller: _barcodeController,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                hintText: "Enter barcode number",
              ),
            ),
            const SizedBox(height: 10),

            const Text(
              "Status",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            TextField(
              controller: _statusController,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                hintText: "Scanned / Pending",
              ),
            ),
            const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: saveBarcodeData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Save Data"),
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Stored Data (Firestore):",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // ---------------- FIRESTORE STREAM ----------------
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("barcode_scanner")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index];

                      return Card(
                        elevation: 2,
                        child: ListTile(
                          title: Text(
                            "Product: ${data["productName"]}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Barcode: ${data["barcode"]}"),
                                Text("Status: ${data["status"]}"),
                                Text("Time: ${data["timestamp"]}"),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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
