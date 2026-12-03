import 'package:flutter/material.dart';
import '../shared/role_workspace.dart';
class UserDashboard extends StatelessWidget { const UserDashboard({super.key}); @override Widget build(BuildContext context)=>const RoleWorkspace(role:'Student / User',title:'Hello, Saleh',subtitle:'Your hostel information and applications in one place.',variant:3,menu:['Dashboard','Explore hostels','Apply for hostel','My applications','My stay details','Payments','Complaints','Conduct record','My profile']); }
