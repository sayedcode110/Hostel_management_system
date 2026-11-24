import '../../models/hostel_model.dart';

class HostelController {
  final List<HostelModel> _hostels = [
    HostelModel(
      name: 'Al Madina Boys Hostel',
      owner: 'Ahmed Ali',
      location: 'Hyderabad',
      phone: '+92 300 1234567',
      rooms: '120',
      students: '248',
      status: 'Approved',
    ),
    HostelModel(
      name: 'City Student Hostel',
      owner: 'Usman Khan',
      location: 'Karachi',
      phone: '+92 301 7654321',
      rooms: '80',
      students: '145',
      status: 'Pending',
    ),
    HostelModel(
      name: 'Royal Girls Hostel',
      owner: 'Sara Ahmed',
      location: 'Sukkur',
      phone: '+92 302 4567890',
      rooms: '60',
      students: '95',
      status: 'Approved',
    ),
    HostelModel(
      name: 'Student Residence',
      owner: 'Bilal Hussain',
      location: 'Nawabshah',
      phone: '+92 303 9876543',
      rooms: '45',
      students: '70',
      status: 'Rejected',
    ),
  ];

  List<HostelModel> get hostels => _hostels;

  int get totalHostels => _hostels.length;

  int get approvedCount => _hostels.where((h) => h.status == 'Approved').length;

  int get pendingCount => _hostels.where((h) => h.status == 'Pending').length;

  int get rejectedCount => _hostels.where((h) => h.status == 'Rejected').length;

  List<HostelModel> searchHostels(String query, String filter) {
    return _hostels.where((hostel) {
      final matchesSearch =
          hostel.name.toLowerCase().contains(query.toLowerCase()) ||
          hostel.owner.toLowerCase().contains(query.toLowerCase()) ||
          hostel.location.toLowerCase().contains(query.toLowerCase());

      final matchesFilter = filter == 'All' || hostel.status == filter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void addHostel(HostelModel hostel) {
    _hostels.add(hostel);
  }

  void updateHostel(int index, HostelModel hostel) {
    _hostels[index] = hostel;
  }

  void deleteHostel(int index) {
    _hostels.removeAt(index);
  }

  void updateStatus(int index, String status) {
    _hostels[index].status = status;
  }
}
