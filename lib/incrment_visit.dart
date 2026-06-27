import 'package:appwrite/appwrite.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Client client;
  late final Databases databases;

  static const endpoint = 'https://p.tmapp.ir/v1';
  static const projectId = '6a33c3ab002a69762b8d';

  static const databaseId = '6a33c3d8002c94b1221a';
  static const collectionId = 'profile_links';

  static const documentId = '6a3dec0a0013e3cfcfcb';

  @override
  void initState() {
    super.initState();

    client = Client()
        .setEndpoint(endpoint)

        .setProject(projectId);


    databases = Databases(client);
  }

  Future<void> increaseVisit() async {
    try {
      print('====================');
      print('Database: $databaseId');
      print('Collection: $collectionId');
      print('Document: $documentId');

      // گرفتن اطلاعات سند
      final doc = await databases.getDocument(

        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
      );

      print('Document Found');
      print(doc.data);

      final currentVisit = (doc.data['visit'] ?? 0) as int;

      // آپدیت
      final updated = await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
        data: {
          'visit': currentVisit + 1,
        },
      );

      print('SUCCESS');
      print(updated.data);
    } on AppwriteException catch (e) {
      print('❌ ERROR');
      print(e.code);
      print(e.type);
      print(e.message);
      print(e.response);
    }
  }

  Future<void> listDocuments() async {
    try {
      final result = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionId,
      );

      print('Documents Count = ${result.documents.length}');

      for (final d in result.documents) {
        print(d.$id);
      }
    } on AppwriteException catch (e) {
      print(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appwrite Test'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: listDocuments,
              child: const Text('List Documents'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  await databases.incrementDocumentAttribute(
                    databaseId: databaseId,
                    collectionId: collectionId,
                    documentId: documentId,
                    attribute: 'visit',
                    value: 1,
                  );

                  print('visit +1 done');
                } on AppwriteException catch (e) {
                  print('error: ${e.message}');
                }
              },
              child: const Text('Increase Visit'),
            )
          ],
        ),
      ),
    );
  }
}