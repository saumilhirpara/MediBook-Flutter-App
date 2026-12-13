import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

class MedicalRecordsScreen extends StatelessWidget {
  const MedicalRecordsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    void add() => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecordScreen()));
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: Column(children: [
            const TopBar(title: 'Medical Records'),
            Expanded(
              child: s.records.isEmpty
                  ? Center(child: SingleChildScrollView(padding: const EdgeInsets.all(30), child: Column(children: [
                      const CircleAvatar(radius: 90, backgroundColor: Color(0xFFD9F4EA), child: Icon(Icons.assignment_outlined, size: 90, color: AppColors.primary)),
                      const SizedBox(height: 34),
                      const Text('Add a medical record.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      const Text('A detailed health history helps a doctor diagnose you btter.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, height: 1.5)),
                      const SizedBox(height: 30),
                      SizedBox(width: 220, child: ElevatedButton(key: const Key('addRecord'), onPressed: add, child: const Text('Add a record'))),
                    ])))
                  : ListView(padding: const EdgeInsets.all(20), children: [
                      for (final r in s.records)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(14), decoration: cardDeco(),
                          child: Row(children: [
                            Container(
                              width: 56, height: 56, decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                              child: Icon(r.type == 'Report' ? Icons.description_outlined : r.type == 'Prescription' ? Icons.medication_outlined : Icons.receipt_outlined, color: AppColors.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(r.type, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                              Text('For ${r.recordFor}', style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                              Text('${fmtDate(r.createdOn)} • ${r.images} file(s)', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                            ])),
                          ]),
                        ),
                      const SizedBox(height: 10),
                      ElevatedButton(onPressed: add, child: const Text('Add a record')),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});
  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  late String _for = AppScope.of(context).userName;
  String _type = 'Prescription';
  DateTime _date = DateTime.now();
  final List<String> _imgs = ['assets/img/p9.jpg'];

  Future<void> _editName() async {
    final c = TextEditingController(text: _for);
    final v = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white, surfaceTintColor: Colors.white,
      title: const Text('Record for'),
      content: TextField(controller: c, autofocus: true),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Save'))],
    ));
    if (v != null && v.isNotEmpty) setState(() => _for = v);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GradientBg(
          child: SafeArea(
            child: Column(children: [
              const TopBar(title: 'Add Records'),
              SizedBox(
                height: 120,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), children: [
                  for (final (i, im) in _imgs.indexed)
                    Padding(padding: const EdgeInsets.only(right: 12), child: Stack(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(im, width: 96, height: 100, fit: BoxFit.cover)),
                      Positioned(right: 2, top: 2, child: InkWell(onTap: () => setState(() => _imgs.removeAt(i)), child: const CircleAvatar(radius: 10, backgroundColor: Colors.white, child: Icon(Icons.close, size: 12)))),
                    ])),
                  InkWell(
                    key: const Key('addImage'),
                    onTap: () => setState(() => _imgs.add('assets/img/p${(_imgs.length + 3) % 11}.jpg')),
                    child: Container(
                      width: 96, decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                      child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, color: AppColors.primary, size: 30), Text('Add more\nimages', textAlign: TextAlign.center, style: TextStyle(color: AppColors.primary, fontSize: 12))]),
                    ),
                  ),
                ]),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 20)]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _field('Record for', _for, _editName),
                  const Divider(height: 28),
                  const Text('Type of record', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Row(children: [
                    for (final t in [('Report', Icons.description_outlined), ('Prescription', Icons.medication_outlined), ('Invoice', Icons.receipt_outlined)])
                      Expanded(child: InkWell(
                        key: Key('type_${t.$1}'),
                        onTap: () => setState(() => _type = t.$1),
                        child: Column(children: [
                          Icon(t.$2, color: _type == t.$1 ? AppColors.primary : AppColors.grey),
                          const SizedBox(height: 4),
                          Text(t.$1, style: TextStyle(fontSize: 12, color: _type == t.$1 ? AppColors.primary : AppColors.grey)),
                        ]),
                      )),
                  ]),
                  const Divider(height: 28),
                  _field('Record created on', fmtDate(_date), _pickDate),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    key: const Key('uploadRecord'),
                    onPressed: () {
                      if (_imgs.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one image')));
                        return;
                      }
                      AppScope.of(context).addRecord(MedicalRecord(recordFor: _for, type: _type, createdOn: _date, images: _imgs.length));
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record uploaded successfully')));
                    },
                    child: const Text('Upload record'),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );

  Widget _field(String label, String value, VoidCallback onEdit) => InkWell(
        onTap: onEdit,
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w500)),
          ])),
          const Icon(Icons.edit, color: AppColors.primary, size: 18),
        ]),
      );
}
