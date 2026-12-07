import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/fit_in_view_model.dart';

void main() {
  test('reads 8:30, 08:30 and 0830, never 25:00 or 8h', () {
    expect(FitInViewModel.parse('8:30'), const FitInTime(8, 30));
    expect(FitInViewModel.parse(' 08:30 '), const FitInTime(8, 30));
    expect(FitInViewModel.parse('0830'), const FitInTime(8, 30));
    expect(FitInViewModel.parse('930'), const FitInTime(9, 30));
    expect(FitInViewModel.parse('25:00'), isNull);
    expect(FitInViewModel.parse('10:60'), isNull);
    expect(FitInViewModel.parse('8h'), isNull);
  });

  test('starts with the time given', () {
    expect(
      FitInViewModel(initial: const FitInTime(7, 5)).state,
      const FitInFieldState(text: '07:05', time: FitInTime(7, 5)),
    );
  });

  blocTest<FitInViewModel, FitInFieldState>(
    'typing: empty, invalid, an hour',
    build: FitInViewModel.new,
    act: (viewModel) => viewModel
      ..edit('')
      ..edit('8h')
      ..edit('8:30'),
    expect: () => [
      const FitInFieldState(),
      const FitInFieldState(text: '8h', invalid: true),
      const FitInFieldState(text: '8:30', time: FitInTime(8, 30)),
    ],
  );
}
