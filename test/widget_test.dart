import 'package:flutter_test/flutter_test.dart';
import 'package:minum_cekk_app/models/beverage_model.dart';

void main() {
  test('BeverageModel.fromMap parses Supabase row', () {
    final model = BeverageModel.fromMap({
      'name': 'Nescafe Ice Black Kaleng 220ml',
      'display_name': 'Nescafe Ice Black',
      'image_url': 'https://example.com/nescafe.png',
      'volume': '220ml',
      'ingredients': 'Air, gula, kopi instan.',
      'nutrition_facts': 'Gula: 14g',
      'health_grade': 'Hati-Hati',
      'is_popular': false,
      'index': 1,
    });

    expect(model.name, 'Nescafe Ice Black Kaleng 220ml');
    expect(model.imageUrl, 'https://example.com/nescafe.png');
    expect(model.volume, '220ml');
    expect(model.healthGrade, 'Hati-Hati');
    expect(model.isPopular, isFalse);
  });

  test('BeverageModel.fromMap handles missing fields', () {
    final model = BeverageModel.fromMap({});

    expect(model.name, '');
    expect(model.imageUrl, '');
    expect(model.volume, '');
    expect(model.healthGrade, '');
    expect(model.isPopular, isFalse);
  });
}
