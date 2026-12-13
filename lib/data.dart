import 'package:flutter/material.dart';

class Doctor {
  final String id, name, specialty, image, experience, fee, nextAvailable;
  final double rating;
  final int ratingPercent, stories, patients, followers;
  final String about;
  bool favourite;
  Doctor({
    required this.id, required this.name, required this.specialty, required this.image,
    required this.experience, required this.fee, required this.nextAvailable,
    required this.rating, required this.ratingPercent, required this.stories,
    this.patients = 500, this.followers = 700, this.favourite = false,
    this.about = '',
  });
}

enum ApptStatus { upcoming, completed, cancelled }

class Appointment {
  final String id;
  final Doctor doctor;
  DateTime dateTime;
  ApptStatus status;
  String patientName, contact, patientType, payment;
  int reminderMins;
  Appointment({
    required this.id, required this.doctor, required this.dateTime, this.status = ApptStatus.upcoming,
    this.patientName = 'Abdullah Mamun', this.contact = '', this.patientType = 'My Self',
    this.payment = 'Card', this.reminderMins = 25,
  });
}

class MedicalRecord {
  final String recordFor, type;
  final DateTime createdOn;
  final int images;
  MedicalRecord({required this.recordFor, required this.type, required this.createdOn, required this.images});
}

class Comment {
  final String name, text, image;
  Comment(this.name, this.text, this.image);
}

/// Central app state (single source of truth shared through [AppScope]).
DateTime _at(int days, int hour) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + days, hour);
}

class AppState extends ChangeNotifier {
  String userName = 'Abdullah Mamun';
  String email = '';
  String phone = '+8801800000000';
  String dob = 'DD MM YYYY';
  String location = '';
  bool loggedIn = false;
  bool textMessages = true, phoneCalls = true;
  String language = 'English', currency = r'$-USD';

  final List<Doctor> doctors = [
    Doctor(id: 'd1', name: 'Dr. Shruti Kedia', specialty: 'Tooths Dentist', image: 'assets/img/d1.jpg', experience: '7 Years experience', fee: r'$ 28.00/hr', nextAvailable: '10:00 AM tomorrow', rating: 4.5, ratingPercent: 87, stories: 69, favourite: true,
        about: 'Specialist in cosmetic and restorative dentistry with a gentle, patient-first approach.'),
    Doctor(id: 'd2', name: 'Dr. Watamaniuk', specialty: 'Tooths Dentist', image: 'assets/img/d2.jpg', experience: '9 Years experience', fee: r'$ 30.00/hr', nextAvailable: '12:00 AM tomorrow', rating: 4.0, ratingPercent: 74, stories: 78,
        about: 'Experienced dentist focused on preventive care and orthodontics.'),
    Doctor(id: 'd3', name: 'Dr. Crownover', specialty: 'Tooths Dentist', image: 'assets/img/d3.jpg', experience: '5 Years experience', fee: r'$ 25.00/hr', nextAvailable: '11:00 AM tomorrow', rating: 4.5, ratingPercent: 59, stories: 86, favourite: true,
        about: 'General dental surgeon specialising in root canal and implant treatment.'),
    Doctor(id: 'd4', name: 'Dr. Balestra', specialty: 'Tooths Dentist', image: 'assets/img/d4.jpg', experience: '6 Years experience', fee: r'$ 26.00/hr', nextAvailable: '12:00 AM tomorrow', rating: 4.0, ratingPercent: 57, stories: 78,
        about: 'Paediatric-friendly dentist with expertise in oral hygiene programs.'),
    Doctor(id: 'd5', name: 'Dr. Fillerup Grab', specialty: 'Medicine Specialist', image: 'assets/img/d5.jpg', experience: '8 Years experience', fee: r'$ 32.00/hr', nextAvailable: '09:00 AM tomorrow', rating: 4.5, ratingPercent: 90, stories: 120,
        about: 'Internal medicine specialist managing chronic and lifestyle conditions.'),
    Doctor(id: 'd6', name: 'Dr. Blessing', specialty: 'Dentist Specialist', image: 'assets/img/d6.jpg', experience: '6 Years experience', fee: r'$ 24.00/hr', nextAvailable: '01:00 PM tomorrow', rating: 4.0, ratingPercent: 80, stories: 64,
        about: 'Dental specialist with a focus on aesthetic smile design.'),
    Doctor(id: 'd7', name: 'Dr. Pediatrician', specialty: 'Specialist Cardiologist', image: 'assets/img/d7.jpg', experience: '10 Years experience', fee: r'$ 28.00/hr', nextAvailable: '10:00 AM tomorrow', rating: 4.5, ratingPercent: 92, stories: 140, favourite: true,
        about: 'Cardiologist caring for children and adults with heart conditions.'),
    Doctor(id: 'd8', name: 'Dr. Tranquilli', specialty: 'Specialist Medicine', image: 'assets/img/d8.jpg', experience: '6 Years experience', fee: r'$ 20.00/hr', nextAvailable: '10:00 AM tomorrow', rating: 4.0, ratingPercent: 87, stories: 69,
        about: 'Physician experienced in family medicine and preventive health.'),
    Doctor(id: 'd9', name: 'Dr. Luke Whitesell', specialty: 'Specialist Cardiology', image: 'assets/img/d9.jpg', experience: '7 Years experience', fee: r'$ 30.00/hr', nextAvailable: '11:00 AM tomorrow', rating: 4.5, ratingPercent: 76, stories: 98,
        about: 'Interventional cardiologist with hospital and clinic experience.'),
    Doctor(id: 'd10', name: 'Dr. Shoemaker', specialty: 'Specialist Pathology', image: 'assets/img/d10.jpg', experience: '5 Years experience', fee: r'$ 22.00/hr', nextAvailable: '03:00 PM tomorrow', rating: 4.0, ratingPercent: 81, stories: 58, favourite: true,
        about: 'Pathologist providing fast and accurate lab diagnostics.'),
  ];

  late final List<Appointment> appointments = [
    Appointment(id: 'a1', doctor: doctors[0], dateTime: _at(2, 10), status: ApptStatus.upcoming),
    Appointment(id: 'a2', doctor: doctors[1], dateTime: _at(-6, 11), status: ApptStatus.completed),
    Appointment(id: 'a3', doctor: doctors[2], dateTime: _at(-3, 16), status: ApptStatus.cancelled),
  ];

  final List<MedicalRecord> records = [];

  final List<Comment> comments = [
    Comment('Everhart Tween', 'Thanks for sharing doctor', 'assets/img/p1.jpg'),
    Comment('Bonebrake Mash', 'They treat immune system disorders', 'assets/img/p6.jpg'),
    Comment('Handler Wack', 'Thanks the great dentistry', 'assets/img/p5.jpg'),
    Comment('Comfort Love', 'Depending on their education', 'assets/img/p10.jpg'),
  ];

  List<Doctor> get favourites => doctors.where((d) => d.favourite).toList();

  void login(String mail, {String? name}) {
    email = mail;
    if (name != null && name.trim().isNotEmpty) userName = name.trim();
    loggedIn = true;
    notifyListeners();
  }

  void logout() { loggedIn = false; notifyListeners(); }

  void toggleFavourite(Doctor d) { d.favourite = !d.favourite; notifyListeners(); }

  Appointment book({required Doctor doctor, required DateTime when, String? patient, String contact = '', String patientType = 'My Self', String payment = 'Card', int reminder = 25}) {
    final a = Appointment(
      id: 'a${DateTime.now().microsecondsSinceEpoch}', doctor: doctor, dateTime: when,
      patientName: (patient == null || patient.isEmpty) ? userName : patient,
      contact: contact, patientType: patientType, payment: payment, reminderMins: reminder,
    );
    appointments.insert(0, a);
    notifyListeners();
    return a;
  }

  void reschedule(Appointment a, DateTime when) { a.dateTime = when; a.status = ApptStatus.upcoming; notifyListeners(); }
  void cancel(Appointment a) { a.status = ApptStatus.cancelled; notifyListeners(); }
  void addRecord(MedicalRecord r) { records.insert(0, r); notifyListeners(); }
  void addComment(String t) { comments.add(Comment(userName, t, 'assets/img/p9.jpg')); notifyListeners(); }
  void updateProfile({required String name, required String phone, required String dob, required String location}) {
    userName = name; this.phone = phone; this.dob = dob; this.location = location; notifyListeners();
  }
  void setPref(VoidCallback f) { f(); notifyListeners(); }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const monthsFull = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '${h.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
}
String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]}, ${d.year}';
String fmtDateShort(DateTime d) => '${d.day} ${_months[d.month - 1]}';
String fmtDateTime(DateTime d) => '${fmtDate(d)} | ${fmtTime(d)}';
