import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = '/dashboard';

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  final _baseUrl = 'http://10.0.2.2:8015';
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _requests = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final request = await _client.getUrl(
        Uri.parse('$_baseUrl/admin/requests'),
      );
      final token = AuthSession.token;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode >= 400) {
        throw HttpException(body);
      }
      final decoded = jsonDecode(body) as List;
      if (!mounted) return;
      setState(() {
        _requests = decoded.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Dashboard admin indisponible ou acces refuse';
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus(int requestId, String status) async {
    try {
      final request = await _client.putUrl(
        Uri.parse('$_baseUrl/admin/requests/$requestId/status'),
      );
      final token = AuthSession.token;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'statut': status}));
      final response = await request.close();
      if (response.statusCode >= 400) {
        throw HttpException(await utf8.decoder.bind(response).join());
      }
      await _load();
      _showSnack('Statut mis a jour');
    } catch (_) {
      _showSnack('Modification impossible');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: const Text('Dashboard admin'),
        backgroundColor: AppColors.backgroundTop,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: const TextStyle(color: Colors.white)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${_requests.length} demandes soumises',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ..._requests.map(_requestCard),
              ],
            ),
    );
  }

  Widget _requestCard(Map<String, dynamic> request) {
    final completion = Map<String, dynamic>.from(request['completion'] ?? {});
    final documents = List<Map<String, dynamic>>.from(
      request['documents'] ?? [],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request['numero_dossier'] as String? ??
                  'Demande #${request['id']}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text('Citoyen: ${request['citoyen_id']}'),
            Text('Statut: ${request['statut']}'),
            Text(
              'Completude: ${completion['provided'] ?? 0}/${completion['total'] ?? 0}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Documents fournis',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            if (documents.isEmpty)
              const Text('Aucun document lie')
            else
              ...documents.map(
                (document) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.insert_drive_file_outlined),
                  title: Text(document['nom'] as String? ?? ''),
                  subtitle: Text(
                    document['required_document'] as String? ?? 'Non type',
                  ),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                _statusButton(request['id'] as int, 'EN_TRAITEMENT'),
                _statusButton(request['id'] as int, 'PRETE'),
                _statusButton(request['id'] as int, 'TERMINEE'),
                _statusButton(request['id'] as int, 'REFUSEE'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusButton(int requestId, String status) {
    return OutlinedButton(
      onPressed: () => _updateStatus(requestId, status),
      child: Text(status),
    );
  }
}
