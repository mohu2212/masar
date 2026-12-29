import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:masar/modules/ride_module/data/simulation/newest_update_sender.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';

import '../../../../helpers/ride_fixtures.dart';

void main() {
  test('offline, one report is on its way and only the newest waits', () async {
    final sent = <int>[];
    final network = Completer<void>();
    final sender = NewestUpdateSender((update) {
      sent.add(update.sequence);
      return sent.length == 1 ? network.future : Future.value();
    });

    for (var sequence = 0; sequence < 30; sequence++) {
      sender.add(reportAt(sequence / 30, sequence: sequence));
    }
    await pumpEventQueue();
    expect(sent, [0]);

    network.complete();
    await pumpEventQueue();
    expect(sent, [0, 29]);
  });

  test('a report that fails does not stop the next one', () async {
    final sent = <int>[];
    final sender = NewestUpdateSender((CaptainUpdateEntity update) async {
      sent.add(update.sequence);
      if (update.sequence == 0) throw StateError('refused');
    });

    sender.add(reportAt(0, sequence: 0));
    await pumpEventQueue();
    sender.add(reportAt(0.1, sequence: 1));
    await pumpEventQueue();

    expect(sent, [0, 1]);
  });

  test('a cleared report is never sent', () async {
    final sent = <int>[];
    final network = Completer<void>();
    final sender = NewestUpdateSender((update) {
      sent.add(update.sequence);
      return network.future;
    });

    sender
      ..add(reportAt(0, sequence: 0))
      ..add(reportAt(0.1, sequence: 1))
      ..clear();
    network.complete();
    await pumpEventQueue();

    expect(sent, [0]);
  });
}
