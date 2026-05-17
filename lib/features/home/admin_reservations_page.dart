import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminReservationsPage extends StatefulWidget {
  const AdminReservationsPage({super.key});

  @override
  State<AdminReservationsPage> createState() => _AdminReservationsPageState();
}

class _AdminReservationsPageState extends State<AdminReservationsPage> {
  late Future<List<dynamic>> reservationsFuture;

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  void loadReservations() {
    reservationsFuture = ApiService.getAllReservations();
  }

  void refreshReservations() {
    setState(() {
      loadReservations();
    });
  }

  String formatMinutes(int totalMinutes) {
    final hour = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final minute = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> deleteReservation(int id) async {
    try {
      await ApiService.deleteReservation(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rezervasyon admin tarafından iptal edildi'),
        ),
      );

      setState(() {
        loadReservations();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
          ),
        ),
      );
    }
  }

  void showDeleteDialog(int id, String machineName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rezervasyonu İptal Et'),
        content: Text(
          '$machineName için bu rezervasyonu admin olarak iptal etmek istediğine emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await deleteReservation(id);
            },
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tüm Rezervasyonlar'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: refreshReservations,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: reservationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Hata: ${snapshot.error}'),
            );
          }

          final reservations = snapshot.data ?? [];

          if (reservations.isEmpty) {
            return const Center(
              child: Text(
                'Henüz rezervasyon yok',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              final type = reservation['reservation_type'] ?? '';
              final isWashing = type == 'çamaşır' || type == 'washing';
              final int id = reservation['id'];
              final String machineName = reservation['machine_name'] ?? '';
              final int endMinutes = reservation['end_minutes'] ?? 0;

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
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
                        title: Text(
                          machineName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Kullanıcı: ${reservation['user_email']}'),
                            Text('Tarih: ${reservation['date']}'),
                            Text(
                              '${reservation['time']} - ${formatMinutes(endMinutes)}',
                            ),
                            Text(
                              '${reservation['reservation_type']} • ${reservation['duration']} dk',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showDeleteDialog(id, machineName);
                          },
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Rezervasyonu İptal Et'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}