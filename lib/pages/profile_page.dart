import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();

  String _profileImageBase64 = '';
  bool _isLoading = false;
  bool _isUploadingImage = false;

  static const int MAX_IMAGE_SIZE_KB = 150;
  static const int MAX_DIMENSION = 512;

  /* ================= FETCH USER ================= */

  Future<void> _getUserData() async {
    setState(() => _isLoading = true);

    const storage = FlutterSecureStorage();
    final email = await storage.read(key: 'email');
    if (email == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('http://localhost:9090/api/personalinfo/$email'),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _emailController.text = data['email'] ?? '';
          _usernameController.text = data['username'] ?? '';
          final base64Image = data['profile_image'] ?? '';
          // Append timestamp cache-buster
          _profileImageBase64 = base64Image.isEmpty
              ? ''
              : '$base64Image?cb=${DateTime.now().millisecondsSinceEpoch}';
        });
      }
    } catch (_) {
      // handle errors silently
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /* ================= BASE64 DECODE ================= */

  Uint8List? _decodeBase64(String base64) {
    if (base64.isEmpty) return null;
    try {
      final clean = base64.split('?').first.split(',').last; // remove cb param
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  Widget _profileAvatar() {
    final bytes = _decodeBase64(_profileImageBase64);

    return CircleAvatar(
      radius: 60,
      backgroundColor: Colors.grey.shade300,
      child: bytes == null
          ? const Icon(Icons.person, size: 60, color: Colors.white)
          : ClipOval(
              child: Image.memory(
                bytes,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),
    );
  }

  /* ================= IMAGE PROCESS (WEB SAFE) ================= */

  Future<String?> _processImage(XFile file) async {
    try {
      final rawBytes = await file.readAsBytes();

      img.Image? image = img.decodeImage(rawBytes);
      if (image == null) return null;

      // Resize if too big
      image = img.copyResize(
        image,
        width: image.width > MAX_DIMENSION ? MAX_DIMENSION : image.width,
        height: image.height > MAX_DIMENSION ? MAX_DIMENSION : image.height,
      );

      int quality = 85;
      late List<int> jpg;

      do {
        jpg = img.encodeJpg(image, quality: quality);
        quality -= 5;
      } while (jpg.length > MAX_IMAGE_SIZE_KB * 1024 && quality > 40);

      return 'data:image/jpeg;base64,${base64Encode(jpg)}';
    } catch (e) {
      debugPrint('Image processing failed: $e');
      return null;
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (_isUploadingImage) return;

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      setState(() => _isUploadingImage = true);

      final processed = await _processImage(picked);
      if (processed == null) return;

      // Update UI instantly with cache-buster
      setState(() => _profileImageBase64 =
          '$processed?cb=${DateTime.now().millisecondsSinceEpoch}');

      await _updateProfileImage(processed);
    } catch (e) {
      debugPrint('Pick/upload image failed: $e');
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  /* ================= UPDATE API ================= */

  Future<void> _updateProfileImage(String base64) async {
    const storage = FlutterSecureStorage();
    final email = await storage.read(key: 'email');
    if (email == null) return;

    try {
      final res = await http.put(
        Uri.parse('http://localhost:9090/api/personalinfo/$email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'profile_image': base64}),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.statusCode == 200 ? 'Profile image updated ✅' : 'Upload failed ❌',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload failed ❌')),
      );
    }
  }

  /* ================= LOGOUT ================= */

  Future<void> _logout() async {
    const storage = FlutterSecureStorage();
    await storage.deleteAll();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  /* ================= UI ================= */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF6D5DF6),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      _profileAvatar(),
                      if (_isUploadingImage) const CircularProgressIndicator(),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickAndUploadImage,
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.edit, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ),
    );
  }
}
