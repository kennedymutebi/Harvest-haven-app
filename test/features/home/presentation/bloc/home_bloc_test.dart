import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('HomeCubit starts in initial state', () {
    final cubit = HomeCubit(getDashboard: MockGetDashboard());
    addTearDown(cubit.close);
    expect(cubit.state, const HomeState(status: ViewStatus.initial));
  });
}
