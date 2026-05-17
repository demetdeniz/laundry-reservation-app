import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../data/app_data.dart';
import '../auth/login_page.dart';
import 'admin_schedule_page.dart';
import 'admin_reservations_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  static const String baseUrl = 'http://127.0.0.1:5000';

  List machines = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMachines();
  }

  Future<void> fetchMachines() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/machines'));

      if (res.statusCode == 200) {
        setState(() {
          machines = jsonDecode(res.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Makineler alınamadı')),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  Future<void> addMachine(String name, String type) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/machines'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'type': type,
        }),
      );

      if (res.statusCode == 201) {
        await fetchMachines();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Makine eklendi')),
        );
      } else {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Makine eklenemedi')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  Future<void> deleteMachine(int id) async {
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/machines/$id'),
      );

      if (res.statusCode == 200) {
        await fetchMachines();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Makine silindi')),
        );
      } else {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Makine silinemedi')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  Future<void> toggleBroken(int id, bool current) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/machines/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'is_broken': !current,
        }),
      );

      if (res.statusCode == 200) {
        await fetchMachines();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !current ? 'Makine arızalı olarak işaretlendi' : 'Makine aktif duruma alındı',
            ),
          ),
        );
      } else {
        final data = jsonDecode(res.body);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['error'] ?? 'Makine durumu güncellenemedi'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    }
  }

  void showAddDialog() {
    String name = '';
    String type = 'washing';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Makine Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Makine Adı'),
              onChanged: (val) => name = val,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'washing', child: Text('Çamaşır')),
                DropdownMenuItem(value: 'drying', child: Text('Kurutma')),
              ],
              onChanged: (val) {
                if (val != null) type = val;
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              addMachine(name, type);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  void logout() {
    AppData.currentUserEmail = '';
    AppData.currentUserRole = '';

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminSchedulePage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Yarın Planını Gör'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminReservationsPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list_alt),
                    label: const Text('Tüm Rezervasyonları Gör'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Çıkış Yap'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              itemCount: machines.length,
              itemBuilder: (context, index) {
                final m = machines[index];
                final bool isBroken = m['is_broken'] ?? false;
                final bool isWashing = (m['type'] ?? '') == 'washing';

                return Card(
                  color: isBroken ? Colors.red.shade100 : null,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isWashing
                            ? Colors.blue.shade100
                            : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isWashing
                            ? Icons.local_laundry_service
                            : Icons.dry,
                        color: isWashing ? Colors.blue : Colors.orange,
                      ),
                    ),
                    title: Text(m['name'] ?? ''),
                    subtitle: Text(
                      '${m['type']} • ${isBroken ? "Arızalı" : "Aktif"}',
                      style: TextStyle(
                        color: isBroken ? Colors.red : Colors.green,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: isBroken ? 'Aktif yap' : 'Arızalı yap',
                          icon: Icon(
                            Icons.warning_amber_rounded,
                            color: isBroken ? Colors.red : Colors.grey,
                          ),
                          onPressed: () {
                            toggleBroken(m['id'], isBroken);
                          },
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            deleteMachine(m['id']);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}