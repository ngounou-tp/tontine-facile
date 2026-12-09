import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/core/errors/app_exception.dart';
import 'package:tontinefacile/core/errors/politique_reessai.dart';

void main() {
  test('un refus métier ne se réessaie pas : il s’affiche tout de suite', () {
    expect(politiqueReessai(0, const DonneesInvalidesException('order_not_found')), isNull);
    expect(politiqueReessai(0, const ActionNonAutoriseeException()), isNull);
    expect(politiqueReessai(0, StateError('bug')), isNull);
  });

  test('une panne réseau se réessaie trois fois, de plus en plus espacé', () {
    final delais = [for (var i = 0; i < 4; i++) politiqueReessai(i, const NetworkException())];
    expect(delais, [
      const Duration(milliseconds: 400),
      const Duration(milliseconds: 800),
      const Duration(milliseconds: 1600),
      null,
    ]);
    expect(politiqueReessai(0, Exception('socket')), const Duration(milliseconds: 400));
  });
}
