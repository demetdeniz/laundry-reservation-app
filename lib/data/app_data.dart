class Machine {
  final String name;
  final String type;
  bool isBroken;

  Machine({
    required this.name,
    required this.type,
    this.isBroken = false,
  });
}

class ReservationItem {
  final String userEmail;
  final String machineName;
  final String reservationType;
  final int duration;
  final String time;
  final int startMinutes;
  final int endMinutes;
  final String date;

  ReservationItem({
    required this.userEmail,
    required this.machineName,
    required this.reservationType,
    required this.duration,
    required this.time,
    required this.startMinutes,
    required this.endMinutes,
    required this.date,
  });
}

class AppData {
  static List<Machine> machines = [];
  static List<ReservationItem> reservations = [];

  static String currentUserEmail = '';
  static String currentUserRole = '';
}