class Hostel {
  final String id, name, city, address, owner, phone, type;
  final int rooms, beds, occupied;
  final double monthlyFee;
  final bool active;
  const Hostel({required this.id, required this.name, required this.city, required this.address, required this.owner, required this.phone, required this.type, required this.rooms, required this.beds, required this.occupied, required this.monthlyFee, this.active = true});
  double get occupancy => beds == 0 ? 0 : occupied / beds;
}
