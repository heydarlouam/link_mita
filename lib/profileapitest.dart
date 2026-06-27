import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile API Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ProfileTestPage(),
    );
  }
}

class ProfileTestPage extends StatefulWidget {
  const ProfileTestPage({super.key});

  @override
  State<ProfileTestPage> createState() => _ProfileTestPageState();
}

class _ProfileTestPageState extends State<ProfileTestPage> {
  String _result = 'Click the button to fetch data';
  bool _isLoading = false;

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _result = 'Loading...';
    });

    try {
      final dio = Dio();

      // تغییر: ارسال به Proxy محلی به جای مستقیم به Appwrite
      final response = await dio.post(
        'http://localhost:3000/proxy',  // ← تغییر اینجا
        data: {'domain': 'heydarlouam.ir'},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            // Host و X-Appwrite-Key دیگه اینجا نیاز نیست چون Proxy اضافه میکنه
          },
        ),
      );

      setState(() {
        _isLoading = false;
        _result = _formatJson(response.data);
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _result = '❌ Error: $e\n\nMake sure proxy is running on localhost:3000';
      });
    }
  }

  String _formatJson(Map<String, dynamic> json) {
    try {
      final profile = json['profile'];

      String result = '''
✅ Status: ${json['success']}
📝 Message: ${json['message']}
🔍 Search Method: ${json['searchMethod']}

═══════════════════════════════════
📱 PROFILE INFO:
═══════════════════════════════════
👤 Full Name: ${profile['fullname']}
🏷️ Brand Name: ${profile['brand_name']}
📝 Bio: ${profile['bio']}
📞 Phone: ${profile['phone']}
🌐 Domain: ${profile['domain_url']}
🆔 ID: ${profile['\$id']}
📅 Created: ${profile['\$createdAt']}
📅 Updated: ${profile['\$updatedAt']}

═══════════════════════════════════
🏦 BANK CARDS (${profile['bank_cards'].length}):
═══════════════════════════════════
''';

      for (var card in profile['bank_cards']) {
        result += '''
  • ${card['name_fa']}
    📇 Card: ${card['card_number']}
    🏦 Shaba: ${card['shaba_number']}
    👤 Fullname: ${card['fullname']}
''';
      }

      result += '''
═══════════════════════════════════
🔗 SOCIAL MEDIA (${profile['links']['social'].length}):
═══════════════════════════════════
''';

      for (var link in profile['links']['social']) {
        result += '''
  • ${link['name_fa']}
    🔗 ${link['link_url']}
''';
      }

      result += '''
═══════════════════════════════════
📝 BLOGS (${profile['links']['blog_web'].length}):
═══════════════════════════════════
''';

      for (var link in profile['links']['blog_web']) {
        result += '''
  • ${link['name_fa']}
    🔗 ${link['link_url']}
''';
      }

      result += '''
═══════════════════════════════════
📍 ADDRESSES (${profile['links']['address'].length}):
═══════════════════════════════════
''';

      for (var link in profile['links']['address']) {
        result += '''
  • ${link['name_fa']}
    🔗 ${link['link_url']}
''';
      }

      return result;
    } catch (e) {
      return '❌ Error parsing data: $e\n\nRaw data:\n${json.toString()}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile API Test'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchProfile,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchProfile,
              icon: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.cloud_download),
              label: Text(_isLoading ? 'Fetching...' : '📥 Fetch Profile Data'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.shade700,
                    width: 1,
                  ),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    _result,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}