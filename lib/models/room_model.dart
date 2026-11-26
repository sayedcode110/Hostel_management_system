class Room {
  final String id;
  String number;
  int floor;
  int capacity;
  int rentPerBed;

  Room({
    required this.id,
    required this.number,
    required this.floor,
    required this.capacity,
    required this.rentPerBed,
  });

  String get typeLabel {
    switch (capacity) {
      case 1:
        return 'Single';
      case 2:
        return 'Double';
      case 3:
        return 'Triple';
      default:
        return '$capacity-Seater';
    }
  }
}
