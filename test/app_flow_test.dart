import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/data.dart';
import 'package:medibook/main.dart';

Future<void> _loadFonts() async {
  final rubik = FontLoader('Rubik');
  for (final w in [300, 400, 500, 600, 700]) {
    rubik.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Rubik-$w.ttf').readAsBytesSync())));
  }
  await rubik.load();
}

void main() {
  setUpAll(_loadFonts);
  testWidgets('Onboarding -> Sign up -> Find doctor -> Book & pay -> My Appointments', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    final state = AppState();
    await t.pumpWidget(MediBookApp(state: state));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Find Trusted Doctors'), findsOneWidget);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text('Join us to start searching'), findsOneWidget);
    await t.tap(find.byKey(const Key('signUpBtn')));
    await t.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);
    await t.enterText(find.byKey(const Key('suName')), 'Abdullah Mamun');
    await t.enterText(find.byKey(const Key('suEmail')), 'abdullah@mail.com');
    await t.enterText(find.byKey(const Key('suPass')), 'secret123');
    await t.tap(find.byKey(const Key('agree')));
    await t.tap(find.byKey(const Key('signUpBtn')));
    await t.pumpAndSettle();
    expect(find.text('Find Your Doctor'), findsOneWidget);

    // Search -> Find Doctors -> Book Now -> Select Time
    await t.tap(find.byKey(const Key('search')).first);
    await t.pumpAndSettle();
    expect(find.text('Find Doctors'), findsOneWidget);
    await t.tap(find.byKey(const Key('book_d2')));
    await t.pumpAndSettle();
    expect(find.text('Select Time'), findsOneWidget);
    expect(find.text('No slots available'), findsWidgets);
    await t.tap(find.byKey(const Key('nextAvail')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('ts_3:00 PM')));
    await t.drag(find.text('Afternoon 7 slots'), const Offset(0, -400));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('pay_Insurance Coverage')));
    await t.tap(find.byKey(const Key('pay_Insurance Coverage')));
    final before = state.appointments.length;
    await t.tap(find.byKey(const Key('payConfirm')));
    await t.pumpAndSettle();
    expect(find.text('Thank You !'), findsOneWidget);
    expect(state.appointments.length, before + 1);
    expect(state.appointments.first.payment, 'Insurance Coverage');
    await t.tap(find.byKey(const Key('doneBtn')));
    await t.pumpAndSettle();
    expect(find.text('My Appointments'), findsOneWidget);

    // Cancel the new appointment
    await t.tap(find.byKey(Key('more_${state.appointments.first.id}')));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel appointment'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('confirmCancel')));
    await t.pumpAndSettle();
    expect(state.appointments.first.status, ApptStatus.cancelled);
  });

  testWidgets('Doctor details -> appointment form -> calendar -> payment sheet', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    final state = AppState();
    await t.pumpWidget(MediBookApp(state: state));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    await t.tap(find.text('Have an account? Log in'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('liEmail')), 'a@b.com');
    await t.enterText(find.byKey(const Key('liPass')), 'secret123');
    await t.tap(find.byKey(const Key('loginBtn')));
    await t.pumpAndSettle();
    await t.tap(find.text('Dr. Fillerup Grab').first, warnIfMissed: false);
    await t.pumpAndSettle();
    if (find.text('Doctor Details').evaluate().isEmpty) { await t.ensureVisible(find.text('Dr. Fillerup Grab').first); await t.pumpAndSettle(); await t.tap(find.text('Dr. Fillerup Grab').first); }
    await t.pumpAndSettle();
    expect(find.text('Doctor Details'), findsOneWidget);
    await t.tap(find.byKey(const Key('detailsBook')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('patientName')), 'Ali');
    await t.enterText(find.byKey(const Key('patientPhone')), '03001234567');
    await t.tap(find.byKey(const Key('formNext')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('nextMonth')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('day_15')));
    await t.tap(find.byKey(const Key('slot_03:00 PM')));
    await t.tap(find.byKey(const Key('calConfirm')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sheet_Card')));
    await t.tap(find.byKey(const Key('sheetPay')));
    await t.pumpAndSettle();
    expect(find.text('Thank You !'), findsOneWidget);
    expect(state.appointments.first.patientName, 'Ali');
    expect(state.appointments.first.dateTime.hour, 15);
  });
}
