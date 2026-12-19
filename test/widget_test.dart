import 'package:flutter_test/flutter_test.dart';
import 'package:med_reminder_app/controllers/vitals/vitals_controller.dart';
import 'package:med_reminder_app/main.dart';
import 'package:med_reminder_app/models/appointment/hospital_model.dart';
import 'package:med_reminder_app/models/medicine/medicine_model.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MedicareApp());
    expect(find.byType(MedicareApp), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  test('BMI calculation returns accurate category', () {
    final controller = VitalsController();
    final normal = controller.calculateBmi(weightKg: 68, heightCm: 170);
    expect(normal['category'], 'Normal Weight');
    expect(normal['status'], 'Normal');

    final overweight = controller.calculateBmi(weightKg: 85, heightCm: 170);
    expect(overweight['category'], 'Overweight');
    expect(overweight['status'], 'Warning');
  });

  test('MedicineModel low stock & type image asset work', () {
    final medLow = MedicineModel(
      userId: 1,
      name: 'Augmentin',
      dosage: '625 mg',
      type: 'Syrup',
      time: '02:00 PM',
      stockCount: 4,
    );
    final medOk = medLow.copyWith(stockCount: 14, type: 'Tablet');
    expect(medLow.isLowStock, true);
    expect(medLow.typeImageAsset, 'assets/images/med_syrup.jpg');
    expect(medOk.isLowStock, false);
    expect(medOk.typeImageAsset, 'assets/images/med_pills.jpg');
  });

  test('Hospital directory contains partner hospitals with images', () {
    expect(HospitalModel.directory.length, 4);
    for (final h in HospitalModel.directory) {
      expect(h.imageAsset.startsWith('assets/images/'), true);
    }
  });
}
