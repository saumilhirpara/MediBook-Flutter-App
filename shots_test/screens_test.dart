import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/data.dart';
import 'package:medibook/screens/home.dart';
import 'package:medibook/screens/doctors.dart';
import 'package:medibook/screens/booking.dart';
import 'package:medibook/screens/appointments.dart';
import 'package:medibook/screens/records.dart';
import 'package:medibook/screens/profile.dart';
import 'package:medibook/screens/video.dart';
import 'package:medibook/screens/auth.dart';
import 'package:medibook/theme.dart';

Future<void> _fonts() async {
  final r = FontLoader('Rubik');
  for (final w in [300, 400, 500, 600, 700]) { r.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Rubik-$w.ttf').readAsBytesSync()))); }
  await r.load();
  final home = Platform.environment['HOME'];
  final m = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File('$home/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync())));
  await m.load();
}

void main() {
  setUpAll(_fonts);
  final state = AppState()..login('abdullah@mail.com');
  Future<void> shot(WidgetTester t, String name, Widget w, {Future<void> Function()? act}) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    await t.pumpWidget(AppScope(state: state, child: MaterialApp(key: UniqueKey(), debugShowCheckedModeBanner: false, theme: buildTheme(), builder: (c, ch) => RepaintBoundary(key: const Key('rb'), child: ch!), home: w)));
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final img = e.widget as Image;
        await precacheImage(img.image, e);
      }
    });
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    if (act != null) { await act(); await t.pumpAndSettle(const Duration(milliseconds: 500)); 
      await t.runAsync(() async { for (final e in find.byType(Image).evaluate()) { await precacheImage((e.widget as Image).image, e); } });
      await t.pump(); }
    await expectLater(find.byKey(const Key('rb')), matchesGoldenFile('../shots/$name.png'));
  }
  final d = state.doctors;
  testWidgets('shots', (t) async {
    await shot(t, '01_onboarding', const OnboardingScreen());
    await shot(t, '02_signup', const SignUpScreen());
    await shot(t, '03_login', const LoginScreen());
    await shot(t, '04_home', MainShell(key: shellKey));
    await shot(t, '05_menu', MainShell(key: GlobalKey()), act: () => t.tap(find.byKey(const Key('menuBtn'))));
    await shot(t, '06_find_doctors', const FindDoctorsScreen());
    await shot(t, '07_doctor_details', DoctorDetailsScreen(doctor: d[6]));
    await shot(t, '08_appointment_form', AppointmentFormScreen(doctor: d[0]));
    await shot(t, '09_calendar', CalendarScreen(doctor: d[0]), act: () async { await t.tap(find.byKey(const Key('slot_03:00 PM'))); });
    await shot(t, '10_select_time', SelectTimeScreen(doctor: d[0]), act: () async { await t.tap(find.byKey(const Key('dtab_1'))); await t.pumpAndSettle(); await t.tap(find.byKey(const Key('ts_3:00 PM'))); });
    await shot(t, '11_payment_sheet', CalendarScreen(doctor: d[0]), act: () async { await t.tap(find.byKey(const Key('slot_03:00 PM'))); await t.tap(find.byKey(const Key('calConfirm'))); });
    await shot(t, '12_booking_success', SelectTimeScreen(doctor: d[0]), act: () async { await t.tap(find.byKey(const Key('dtab_1'))); await t.pumpAndSettle(); await t.tap(find.byKey(const Key('ts_3:00 PM'))); await t.tap(find.byKey(const Key('payConfirm'))); });
    await shot(t, '13_my_appointments', const MyAppointmentsScreen());
    await shot(t, '14_video', VideoConsultScreen(doctor: d[6]));
    await shot(t, '15_records_empty', const MedicalRecordsScreen());
    await shot(t, '16_add_record', const AddRecordScreen());
    await shot(t, '17_my_doctors', const Scaffold(body: MyDoctorsScreen()));
    await shot(t, '18_profile', const ProfileScreen());
    await shot(t, '19_settings', const SettingsScreen());
    await shot(t, '20_logout', MainShell(key: GlobalKey()), act: () async { await t.tap(find.byKey(const Key('menuBtn'))); await t.pumpAndSettle(); await t.tap(find.byKey(const Key('menuLogout'))); });
  });
}
