import 'package:planly_mobile_app/core/utils/search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matchesQuery', () {
    const f = ['AFLEAD 10.0', 'Recruitment', 'Mahasiswa'];
    expect(matchesQuery('', f), isTrue);
    expect(matchesQuery('aflead', f), isTrue);
    expect(matchesQuery('recruit mahasiswa', f), isTrue); // semua kata, urutan bebas
    expect(matchesQuery('aflead alumni', f), isFalse);
  });
}
