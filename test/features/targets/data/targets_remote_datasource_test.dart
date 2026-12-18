import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-targets');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getTargets calls GET /targets/ and parses targets + drafts safely',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'unread_notifications': 2,
          'available_balance': '500000.00',
          'total_earmarked': '28000.00',
          'targets': [
            {
              'id': '10',
              'name': 'School Fees',
              'saved_amount': '28000.00',
              'target_amount': '35000.00',
              'category': 'education',
              'target_date': '2026-09-30',
              'is_priority': true,
              'is_draft': false,
              'status_caption': 'on track',
              'is_completed': false,
              'is_underfunded': false,
              'progress': 0.8,
            },
          ],
          'drafts': [
            {
              'id': '11',
              'name': 'Emergency',
              'saved_amount': 0,
              'target_amount': '100000.00',
              'category': 'emergency',
              'target_date': null,
              'is_priority': false,
              'is_draft': true,
              'status_caption': '',
              'is_completed': false,
              'is_underfunded': false,
              'progress': 0.0,
            },
          ],
        },
      ),
    ]);
    final ds = TargetsRemoteDataSourceImpl(createDio(adapter));

    final overview = await ds.getTargets();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/targets/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-targets');
    expect(overview.targets.single.savedAmount, 28000);
    expect(overview.targets.single.targetAmount, 35000);
    expect(overview.drafts.single.isDraft, isTrue);
    expect(overview.drafts.single.targetDate, isNull);
  });

  test('createTarget and saveDraft post to /targets/ with is_draft flag',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 201,
        body: {
          'id': '20',
          'name': 'Land Fund',
          'saved_amount': 0,
          'target_amount': 500000,
          'category': 'general',
          'target_date': '2027-01-15',
          'is_priority': true,
          'is_draft': false,
          'status_caption': '',
        },
      ),
      const MockHttpResponse(
        statusCode: 201,
        body: {
          'id': '21',
          'name': 'Draft Fund',
          'saved_amount': 0,
          'target_amount': 200000,
          'category': 'bills_and_debt',
          'target_date': null,
          'is_priority': false,
          'is_draft': true,
          'status_caption': '',
        },
      ),
    ]);
    final ds = TargetsRemoteDataSourceImpl(createDio(adapter));

    final created = await ds.createTarget(
      TargetDraftParams(
        name: 'Land Fund',
        targetAmount: 500000,
        category: TargetCategory.general,
        targetDate: DateTime(2027, 1, 15),
        isPriority: true,
      ),
    );
    final draft = await ds.saveDraft(
      const TargetDraftParams(
        name: 'Draft Fund',
        targetAmount: 200000,
        category: TargetCategory.billsAndDebt,
      ),
    );

    expect(created.id, '20');
    expect(adapter.requests[0].method, 'POST');
    expect(adapter.requests[0].path, '/targets/');
    expect(adapter.requests[0].data, {
      'name': 'Land Fund',
      'target_amount': 500000,
      'category': 'general',
      'target_date': '2027-01-15',
      'is_priority': true,
      'is_draft': false,
    });
    expect(draft.isDraft, isTrue);
    expect(adapter.requests[1].data['is_draft'], isTrue);
    expect(adapter.requests[1].data['category'], 'bills_and_debt');
  });

  test('updateTarget sends PATCH /targets/<id>/ and deleteTarget sends DELETE',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'id': '20',
          'name': 'Updated Land Fund',
          'saved_amount': 100000,
          'target_amount': 600000,
          'category': 'education',
          'target_date': '2027-06-01',
          'is_priority': true,
          'is_draft': false,
          'status_caption': 'reached',
        },
      ),
      const MockHttpResponse(
        statusCode: 200,
        body: {'id': '20', 'action': 'archived', 'is_archived': true},
      ),
    ]);
    final ds = TargetsRemoteDataSourceImpl(createDio(adapter));

    final updated = await ds.updateTarget(
      '20',
      TargetDraftParams(
        name: 'Updated Land Fund',
        targetAmount: 600000,
        category: TargetCategory.education,
        targetDate: DateTime(2027, 6, 1),
        isPriority: true,
      ),
    );
    await ds.deleteTarget('20');

    expect(updated.name, 'Updated Land Fund');
    expect(updated.savedAmount, 100000);
    expect(adapter.requests[0].method, 'PATCH');
    expect(adapter.requests[0].path, '/targets/20/');
    expect(adapter.requests[0].data, {
      'name': 'Updated Land Fund',
      'target_amount': 600000,
      'category': 'education',
      'target_date': '2027-06-01',
      'is_priority': true,
    });
    expect(adapter.requests[1].method, 'DELETE');
    expect(adapter.requests[1].path, '/targets/20/');
  });
}
