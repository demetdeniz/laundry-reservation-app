import 'package:flutter/material.dart';
import '../../data/app_data.dart';

class AdminSchedulePage extends StatelessWidget {
  const AdminSchedulePage({super.key});

  String get tomorrowDate {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    final day = tomorrow.day.toString().padLeft(2, '0');
    final month = tomorrow.month.toString().padLeft(2, '0');
    final year = tomorrow.year.toString();

    return '$day.$month.$year';
  }

  String formatMinutes(int totalMinutes) {
    final hour = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final minute = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final tomorrowReservations = AppData.reservations
        .where((r) => r.date == tomorrowDate)
        .toList();

    tomorrowReservations.sort((a, b) {
      final machineCompare = a.machineName.compareTo(b.machineName);
      if (machineCompare != 0) return machineCompare;
      return a.startMinutes.compareTo(b.startMinutes);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yarın Planı'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: tomorrowReservations.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.event_busy,
                size: 70,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                '$tomorrowDate için rezervasyon bulunmuyor',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
            : Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Yarın İçin Hazır Plan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tomorrowDate,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Toplam rezervasyon: ${tomorrowReservations.length}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: tomorrowReservations.length,
                itemBuilder: (context, index) {
                  final reservation = tomorrowReservations[index];

                  final isWasher =
                      reservation.reservationType == 'Çamaşır';

                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isWasher
                              ? Colors.blue.shade100
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isWasher
                              ? Icons.local_laundry_service
                              : Icons.dry,
                          color: isWasher ? Colors.blue : Colors.orange,
                        ),
                      ),
                      title: Text(
                        reservation.machineName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${reservation.reservationType} • ${reservation.duration} dk',
                          ),
                          Text(
                            '${reservation.time} - ${formatMinutes(reservation.endMinutes)}',
                          ),
                          Text(
                            'Kullanıcı: ${reservation.userEmail}',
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
      ),
    );
  }
}