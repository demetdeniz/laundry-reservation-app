import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../services/api_service.dart';

class ReservationPage extends StatefulWidget {
  final String title;
  final String machineName;

  const ReservationPage({
    super.key,
    required this.title,
    required this.machineName,
  });

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  String? selectedTime;
  int? selectedDuration;
  int? selectedHour;

  bool isLoading = true;
  List<dynamic> allReservations = [];

  static const int openingHour = 9;
  static const int closingHour = 17; // kapanış 17:00
  static const int openingMinutes = openingHour * 60;
  static const int closingMinutes = closingHour * 60;

  final List<int> hourSlots = [9, 10, 11, 12, 13, 14, 15, 16];
  final List<int> minuteSlots = [0, 10, 20, 30, 40, 50];

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    try {
      final data = await ApiService.getAllReservations();

      setState(() {
        allReservations = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Rezervasyonlar alınamadı: ${e.toString().replaceAll('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  List<int> get durations {
    if (widget.title == 'Çamaşır') {
      return [30, 40, 60, 80];
    } else if (widget.title == 'Kurutma') {
      return [60, 120, 180, 240];
    } else {
      return [];
    }
  }

  String get reservationDate {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    final day = tomorrow.day.toString().padLeft(2, '0');
    final month = tomorrow.month.toString().padLeft(2, '0');
    final year = tomorrow.year.toString();

    return '$day.$month.$year';
  }

  int timeToMinutes(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return hour * 60 + minute;
  }

  String formatMinutes(int totalMinutes) {
    final hour = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final minute = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String formatHour(int hour) {
    return hour.toString().padLeft(2, '0');
  }

  List<String> get minuteOptionsForSelectedHour {
    if (selectedHour == null) return [];

    return minuteSlots
        .map(
          (minute) =>
      '${formatHour(selectedHour!)}:${minute.toString().padLeft(2, '0')}',
    )
        .toList();
  }

  bool exceedsWorkingHours(String time) {
    if (selectedDuration == null) return false;

    final start = timeToMinutes(time);
    final end = start + selectedDuration!;
    return end > closingMinutes;
  }

  bool isTimeReserved(String time) {
    if (selectedDuration == null) return false;

    final newStart = timeToMinutes(time);
    final newEnd = newStart + selectedDuration!;

    for (final reservation in allReservations) {
      final sameMachine = reservation['machine_name'] == widget.machineName;
      final sameDate = reservation['date'] == reservationDate;

      if (!sameMachine || !sameDate) continue;

      final startMinutes = reservation['start_minutes'];
      final endMinutes = reservation['end_minutes'];

      final overlaps = newStart < endMinutes && newEnd > startMinutes;

      if (overlaps) {
        return true;
      }
    }

    return false;
  }

  bool hasDailyLimitExceeded() {
    final sameTypeReservations = allReservations.where(
          (reservation) =>
      reservation['user_email'] == AppData.currentUserEmail &&
          reservation['reservation_type'] == widget.title.toLowerCase() &&
          reservation['date'] == reservationDate,
    );

    return sameTypeReservations.isNotEmpty;
  }

  bool hourHasAnyAvailableMinute(int hour) {
    if (selectedDuration == null) return false;

    for (final minute in minuteSlots) {
      final time =
          '${formatHour(hour)}:${minute.toString().padLeft(2, '0')}';

      final start = timeToMinutes(time);

      if (start < openingMinutes) continue;
      if (start >= closingMinutes) continue;
      if (exceedsWorkingHours(time)) continue;
      if (isTimeReserved(time)) continue;

      return true;
    }

    return false;
  }

  Future<void> saveReservation() async {
    if (selectedTime == null || selectedDuration == null) return;

    final start = timeToMinutes(selectedTime!);
    final end = start + selectedDuration!;

    if (start >= closingMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kapanış saatinde veya sonrasında rezervasyon başlatılamaz'),
        ),
      );
      return;
    }

    if (end > closingMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Çamaşırhane kapanış saatini geçen rezervasyon oluşturulamaz'),
        ),
      );
      return;
    }

    if (isTimeReserved(selectedTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu saat aralığı dolu'),
        ),
      );
      return;
    }

    try {
      await ApiService.createReservation(
        email: AppData.currentUserEmail,
        machineName: widget.machineName,
        type: widget.title.toLowerCase(),
        duration: selectedDuration!,
        time: selectedTime!,
        start: start,
        end: end,
        date: reservationDate,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rezervasyon kaydedildi'),
        ),
      );

      setState(() {
        selectedTime = null;
        selectedDuration = null;
        selectedHour = null;
        isLoading = true;
      });

      await loadReservations();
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

  @override
  Widget build(BuildContext context) {
    final bool dailyLimitExceeded = !isLoading && hasDailyLimitExceeded();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    children: [
                      Text(
                        'Seçilen Makine: ${widget.machineName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.title} rezervasyonu oluşturuyorsunuz',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Rezervasyon Tarihi',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      reservationDate,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sistem yalnızca ertesi gün için rezervasyon alır.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (dailyLimitExceeded)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$reservationDate için zaten bir ${widget.title.toLowerCase()} rezervasyonun var.',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (!dailyLimitExceeded) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${widget.title} Süresi Seçin',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: durations.map((duration) {
                    final isSelected = selectedDuration == duration;

                    return ChoiceChip(
                      label: Text('$duration dk'),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          selectedDuration = duration;
                          selectedTime = null;
                          selectedHour = null;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Saat Seçin',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  selectedDuration == null
                      ? 'Önce süre seçin'
                      : 'Önce tam saati seçin, sonra 10 dakikalık aralıklar açılacak',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: hourSlots.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                  ),
                  itemBuilder: (context, index) {
                    final hour = hourSlots[index];
                    final isSelected = selectedHour == hour;
                    final isDisabled = selectedDuration == null;
                    final hasAvailable =
                        !isDisabled && hourHasAnyAvailableMinute(hour);

                    Color bgColor;
                    Color textColor;

                    if (isDisabled) {
                      bgColor = Colors.grey.shade200;
                      textColor = Colors.black54;
                    } else if (!hasAvailable) {
                      bgColor = Colors.grey.shade400;
                      textColor = Colors.white;
                    } else if (isSelected) {
                      bgColor = Colors.indigo;
                      textColor = Colors.white;
                    } else {
                      bgColor = Colors.grey.shade200;
                      textColor = Colors.black;
                    }

                    return GestureDetector(
                      onTap: (isDisabled || !hasAvailable)
                          ? null
                          : () {
                        setState(() {
                          selectedHour = hour;
                          selectedTime = null;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? Colors.indigo.shade700
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            formatHour(hour),
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                if (selectedHour != null) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${formatHour(selectedHour!)}:00 saati için başlangıç dakikası seçin',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Kırmızı slotlar dolu, koyu gri slotlar kapanış saatini aşar',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: minuteOptionsForSelectedHour.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.1,
                    ),
                    itemBuilder: (context, index) {
                      final time = minuteOptionsForSelectedHour[index];
                      final isSelected = selectedTime == time;
                      final isReserved = isTimeReserved(time);
                      final isInvalid = exceedsWorkingHours(time);

                      Color bgColor;
                      Color textColor;

                      if (isInvalid) {
                        bgColor = Colors.grey.shade500;
                        textColor = Colors.white;
                      } else if (isReserved) {
                        bgColor = Colors.red.shade300;
                        textColor = Colors.white;
                      } else if (isSelected) {
                        bgColor = Colors.indigo;
                        textColor = Colors.white;
                      } else {
                        bgColor = Colors.grey.shade200;
                        textColor = Colors.black;
                      }

                      return GestureDetector(
                        onTap: (isReserved || isInvalid)
                            ? null
                            : () {
                          setState(() {
                            selectedTime = time;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.indigo.shade700
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              time,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      children: [
                        const Text(
                          'Rezervasyon Özeti',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text('Kullanıcı: ${AppData.currentUserEmail}'),
                        const SizedBox(height: 6),
                        Text('Makine: ${widget.machineName}'),
                        const SizedBox(height: 6),
                        Text('Tarih: $reservationDate'),
                        const SizedBox(height: 6),
                        Text(
                          'Süre: ${selectedDuration != null ? '$selectedDuration dk' : 'Seçilmedi'}',
                        ),
                        const SizedBox(height: 6),
                        Text('Saat: ${selectedTime ?? 'Seçilmedi'}'),
                        if (selectedTime != null &&
                            selectedDuration != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Bitiş: ${formatMinutes(timeToMinutes(selectedTime!) + selectedDuration!)}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: (selectedTime == null ||
                        selectedDuration == null)
                        ? null
                        : saveReservation,
                    child: const Text('Rezervasyon Yap'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}