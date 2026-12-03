import '../models/hostel.dart';
import '../models/application.dart';
import '../models/room.dart';

class DemoData {
  static const hostels = <Hostel>[
    Hostel(id:'H-1001',name:'Royal Residency',city:'Hyderabad',address:'Auto Bhan Road, Hyderabad',owner:'Ahmed Khan',phone:'+92 300 1234567',type:'Boys Hostel',rooms:42,beds:126,occupied:98,monthlyFee:18000),
    Hostel(id:'H-1002',name:'City Girls Hostel',city:'Hyderabad',address:'Qasimabad, Hyderabad',owner:'Sara Memon',phone:'+92 301 9876543',type:'Girls Hostel',rooms:28,beds:84,occupied:61,monthlyFee:22000),
    Hostel(id:'H-1003',name:'Student Hub',city:'Karachi',address:'Gulshan-e-Iqbal, Karachi',owner:'Usman Ali',phone:'+92 333 7654321',type:'Boys Hostel',rooms:35,beds:105,occupied:73,monthlyFee:20000),
  ];
  static const applications = <HostelApplication>[
    HostelApplication(id:'APP-2048',applicant:'Ali Raza',hostel:'Royal Residency',roomType:'2 Sharing',submitted:'24 Nov 2026',persons:1,status:ApplicationStatus.pending),
    HostelApplication(id:'APP-2047',applicant:'Hassan Ahmed',hostel:'City Girls Hostel',roomType:'Single',submitted:'23 Nov 2026',persons:1,status:ApplicationStatus.underReview),
    HostelApplication(id:'APP-2046',applicant:'Ayesha Noor',hostel:'City Girls Hostel',roomType:'3 Sharing',submitted:'22 Nov 2026',persons:2,status:ApplicationStatus.approved),
    HostelApplication(id:'APP-2045',applicant:'Bilal Shah',hostel:'Student Hub',roomType:'2 Sharing',submitted:'21 Nov 2026',persons:1,status:ApplicationStatus.rejected),
  ];
  static const rooms = <Room>[
    Room(number:'101',type:'Single',floor:'Ground',beds:1,occupied:1,fee:28000),
    Room(number:'102',type:'2 Sharing',floor:'Ground',beds:2,occupied:1,fee:18000),
    Room(number:'201',type:'3 Sharing',floor:'First',beds:3,occupied:3,fee:14000),
    Room(number:'202',type:'2 Sharing',floor:'First',beds:2,occupied:0,fee:18000),
    Room(number:'301',type:'4 Sharing',floor:'Second',beds:4,occupied:2,fee:12000),
  ];
}
