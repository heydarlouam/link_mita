// // lib/services/profile_service.dart
// import 'dart:convert';
//
// import 'package:dio/dio.dart';
// // lib/main.dart
// import 'package:flutter/material.dart';
//
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'پروفایل من',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: const ProfilePage(),
//     );
//   }
// }
//
// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});
//
//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }
//
// class _ProfilePageState extends State<ProfilePage> {
//   final ProfileService _profileService = ProfileService();
//   Map<String, dynamic>? _profileData;
//   bool _isLoading = false;
//   String _error = '';
//
//   Future<void> _loadProfile({
//     String? path,
//     String? domain,
//   }) async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//       _profileData = null;
//     });
//
//     try {
//       final data = path != null
//           ? await _profileService.getProfileByPath(path)
//           : await _profileService.getProfileByDomain(domain!);
//
//       setState(() {
//         _profileData = data;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('پروفایل'),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             ElevatedButton.icon(
//               onPressed: () => _loadProfile(path: 'heydarlouam'),
//               icon: const Icon(Icons.person),
//               label: const Text('بارگیری با path (heydarlouam)'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//             const SizedBox(height: 10),
//             ElevatedButton.icon(
//               onPressed: () => _loadProfile(domain: 'heydarlouam.ir'),
//               icon: const Icon(Icons.public),
//               label: const Text('بارگیری با domain (heydarlouam.ir)'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//                 backgroundColor: Colors.green,
//               ),
//             ),
//             const SizedBox(height: 20),
//             if (_isLoading)
//               const CircularProgressIndicator()
//             else if (_error.isNotEmpty)
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.red.shade50,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   _error,
//                   style: const TextStyle(color: Colors.red),
//                   textAlign: TextAlign.center,
//                 ),
//               )
//             else if (_profileData != null)
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildInfoRow('نام:', _profileData!['fullname']),
//                       _buildInfoRow('برند:', _profileData!['brand_name']),
//                       _buildInfoRow('بیو:', _profileData!['bio']),
//                       _buildInfoRow('تلفن:', _profileData!['phone']),
//                       const SizedBox(height: 8),
//                       const Divider(),
//                       _buildInfoRow('path_url:', _profileData!['path_url']),
//                       _buildInfoRow('domain_url:', _profileData!['domain_url']),
//                     ],
//                   ),
//                 ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(String label, String? value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 80,
//             child: Text(
//               label,
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//           Expanded(
//             child: Text(value ?? '-'),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// final profileService = ProfileService();
//
// // فراخوانی با path
// void getProfileByPathExample() async {
//   try {
//     final profile = await profileService.getProfileByPath('heydarlouam');
//     print('نام: ${profile['fullname']}');
//     print('بیو: ${profile['bio']}');
//   } catch (e) {
//     print('خطا: $e');
//   }
// }
//
// // فراخوانی با domain
// void getProfileByDomainExample() async {
//   try {
//     final profile = await profileService.getProfileByDomain('heydarlouam.ir');
//     print('نام: ${profile['fullname']}');
//     print('بیو: ${profile['bio']}');
//   } catch (e) {
//     print('خطا: $e');
//   }
// }
//
//
//
// class ProfileService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl:
//       'http://192.168.1.100/v1/functions/6a2efca9002c126ac002/executions',
//       connectTimeout: const Duration(seconds: 30),
//     ),
//   );
//
//   static const String _projectId = '6a2e73320014d0e421d5';
//
//   static const String _apiKey = 'standard_c9d6593b29b4dbadfa10f4ab3a82207f6fde60beded815813c66e03065c20fcb3c2c174851ff07ae163016b1398abeb503b84740aa97e133d3253988a06fb804f605a1ac1f9c8eb1f1b4375b14ad3db43e63f1d73b8e89ecc30449ad36eac67592ca771a38ea38d63207f3cc50f0679a666d99da12a0929287a5a7de9bc2bb46';
//
//   Future<Map<String, dynamic>> _execute(
//       Map<String, dynamic> payload,
//       ) async {
//     final execution = await _dio.post(
//       '',
//       data: payload,
//       options: Options(
//         headers: {
//           'X-Appwrite-Project': _projectId,
//           'X-Appwrite-Key': _apiKey,
//           'Content-Type': 'application/json',
//         },
//       ),
//     );
//
//     final executionId = execution.data['\$id'];
//
//     await Future.delayed(const Duration(seconds: 2));
//
//     final result = await _dio.get(
//       '/$executionId',
//       options: Options(
//         headers: {
//           'X-Appwrite-Project': _projectId,
//           'X-Appwrite-Key': _apiKey,
//         },
//       ),
//     );
//
//     final status = result.data['status'];
// print(status);
//     if (status != 'completed') {
//       throw Exception(
//         result.data['errors'] ?? 'Function execution failed',
//       );
//     }
//
//     final responseBody = result.data['responseBody'];
// print(responseBody);
//     if (responseBody == null || responseBody.isEmpty) {
//       throw Exception('Empty response body');
//     }
// print(result);
//     final decoded =
//     jsonDecode(responseBody) as Map<String, dynamic>;
// print(decoded);
//     if (decoded['success'] != true) {
//       throw Exception(
//         decoded['error'] ?? 'Unknown error',
//       );
//     }
//
//     return Map<String, dynamic>.from(decoded['data']);
//   }
//
//   Future<Map<String, dynamic>> getProfileByPath(
//       String pathUrl,
//       ) async {
//     return _execute({
//       'path': pathUrl,
//     });
//   }
//
//   Future<Map<String, dynamic>> getProfileByDomain(
//       String domainUrl,
//       ) async {
//     return _execute({
//       'domain': domainUrl,
//     });
//   }
// }
//
