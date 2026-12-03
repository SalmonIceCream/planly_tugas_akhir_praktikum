import 'package:planly_mobile_app/features/blockchain/models/ledger_block.dart';
import 'package:flutter_test/flutter_test.dart';

LedgerBlock _next(LedgerBlock? prev, String action) => LedgerBlock.next(
      prev,
      userId: 'u1',
      userName: 'Fafa',
      action: action,
      contentId: 'c1',
      contentTitle: 'Teaser',
      now: DateTime.utc(2026, 10, 1, 10),
    );

LedgerBlock _tamper(LedgerBlock b, {String? action, String? prevHash}) =>
    LedgerBlock(
      index: b.index,
      ts: b.ts,
      userId: b.userId,
      userName: b.userName,
      action: action ?? b.action,
      contentId: b.contentId,
      contentTitle: b.contentTitle,
      prevHash: prevHash ?? b.prevHash,
      hash: b.hash, // hash lama dibiarkan, seperti penyerang yang tidak menghitung ulang
    );

void main() {
  late List<LedgerBlock> chain;

  setUp(() {
    final a = _next(null, 'Content Created');
    final b = _next(a, 'Content Edited');
    final c = _next(b, 'Content Rescheduled');
    chain = [a, b, c];
  });

  test('blok pertama menunjuk genesis, blok berikutnya menunjuk hash sebelumnya', () {
    expect(chain[0].prevHash, LedgerBlock.genesisHash);
    expect(chain[1].prevHash, chain[0].hash);
    expect(chain[0].hash.length, 64);
  });

  test('rantai utuh valid', () {
    expect(LedgerBlock.firstInvalid(chain), isNull);
    expect(LedgerBlock.firstInvalid([]), isNull);
  });

  test('isi blok diubah -> terdeteksi di blok itu', () {
    chain[1] = _tamper(chain[1], action: 'Content Approved');
    expect(LedgerBlock.firstInvalid(chain), 1);
  });

  test('tautan prev_hash diputus -> terdeteksi', () {
    chain[2] = _tamper(chain[2], prevHash: 'x' * 64);
    expect(LedgerBlock.firstInvalid(chain), 2);
  });

  test('blok tengah dihapus -> terdeteksi', () {
    chain.removeAt(1);
    expect(LedgerBlock.firstInvalid(chain), isNotNull);
  });
}
