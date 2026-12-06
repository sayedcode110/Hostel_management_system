enum ApplicationStatus { pending, approved, rejected, underReview }
class HostelApplication {
  final String id, applicant, hostel, roomType, submitted;
  final int persons;
  final ApplicationStatus status;
  const HostelApplication({required this.id, required this.applicant, required this.hostel, required this.roomType, required this.submitted, required this.persons, required this.status});
}
