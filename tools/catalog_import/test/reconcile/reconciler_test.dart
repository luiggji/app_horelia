import 'dart:typed_data';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  final bytes = Uint8List.fromList([1, 2, 3]);

  test('plans with the database and does each action', () async {
    final gateway = FakeGateway();
    gateway.files[mediaBucket]!.addAll({
      'e/gallery/old.jpg': bytes,
      'e/gallery/down.jpg': bytes,
      'e/gallery/down.sm.jpg': bytes,
    });
    gateway.files[heldBucket]!.addAll({'e/gallery/back.jpg': bytes});
    gateway.functions['admin_plan_media_reconcile'] = (params) {
      expect(params['p_older_than'], '60 minutes');
      return [
        {
          'action': 'delete',
          'bucket': mediaBucket,
          'name': 'e/gallery/old.jpg',
          'reason': 'unregistered',
        },
        {
          'action': 'hold',
          'bucket': mediaBucket,
          'name': 'e/gallery/down.jpg',
          'reason': 'taken_down',
        },
        {
          'action': 'hold',
          'bucket': mediaBucket,
          'name': 'e/gallery/down.sm.jpg',
          'reason': 'taken_down',
        },
        {
          'action': 'release',
          'bucket': heldBucket,
          'name': 'e/gallery/back.jpg',
          'reason': 'restored',
        },
        {
          'action': 'missing',
          'bucket': mediaBucket,
          'name': 'e/gallery/gone.jpg',
          'reason': 'no_file',
        },
      ];
    };
    final reconciler = Reconciler(gateway);
    final plan = await reconciler.plan();
    expect(plan.map((a) => a.action), [
      'delete',
      'hold',
      'hold',
      'release',
      'missing',
    ]);
    final report = await reconciler.apply(plan);
    expect((report.deleted, report.held, report.released), (1, 2, 1));
    expect(report.missing, ['e/gallery/gone.jpg']);
    expect(report.failed, isEmpty);
    expect(gateway.files[mediaBucket]!.keys, ['e/gallery/back.jpg']);
    expect(gateway.files[heldBucket]!.keys.toSet(), {
      'e/gallery/down.jpg',
      'e/gallery/down.sm.jpg',
    });
  });

  test('moving copies before deleting and is fine when done halfway', () async {
    final gateway = FakeGateway();
    gateway.files[mediaBucket]!['a.jpg'] = bytes;
    gateway.files[heldBucket]!['a.jpg'] = bytes;
    await moveFile(gateway, 'a.jpg', from: mediaBucket, to: heldBucket);
    expect(gateway.files[mediaBucket], isEmpty);
    expect(gateway.files[heldBucket]!.keys, ['a.jpg']);
    await moveFile(gateway, 'b.jpg', from: mediaBucket, to: heldBucket);
    expect(gateway.removed, ['$mediaBucket/a.jpg']);
  });

  test('a failure is reported, and the rest goes on', () async {
    final gateway = _FailingRemove();
    final report = await Reconciler(gateway).apply(const [
      MediaAction('delete', mediaBucket, 'x.jpg', 'unregistered'),
    ]);
    expect(report.deleted, 0);
    expect(report.failed.single, contains('x.jpg'));
  });
}

class _FailingRemove extends FakeGateway {
  @override
  Future<void> remove(String bucket, List<String> paths) async =>
      throw const RemoteError('denied', sqlState: '403');
}
