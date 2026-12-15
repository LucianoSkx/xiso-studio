import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xiso_studio/settings.dart';
import 'package:xiso_studio/state.dart';

void main() {
  test('lote mantém busy entre arquivos e notifica a saída uma vez', () {
    final tmp = Directory.systemTemp.createTempSync('xiso_batch_');
    try {
      final state = AppState(
        settings: Settings.at('${tmp.path}/settings.json'),
      );
      var saidas = 0;
      var estavaOcupado = false;
      state.addListener(() {
        if (estavaOcupado && !state.busy) saidas++;
        estavaOcupado = state.busy;
      });

      state.beginBatch();
      expect(state.busy, isTrue);

      state.setOutcome(RunOutcome.ok);
      state.setOutputDir(tmp.path);
      expect(saidas, 0, reason: 'não deve soltar busy no meio do lote');

      state.endBatch();
      expect(state.busy, isFalse);
      expect(saidas, 1);

      state.endBatch();
      expect(saidas, 1, reason: 'endBatch repetido é inócuo');
    } finally {
      tmp.deleteSync(recursive: true);
    }
  });

  test('cancelar marca o resultado como cancelado, não falha', () async {
    final tmp = Directory.systemTemp.createTempSync('xiso_cancel_');
    try {
      final state = AppState(
        settings: Settings.at('${tmp.path}/settings.json'),
      );
      state.exe = '/bin/sleep';
      state.ready = true;

      final execucao = state.run(const ['30'], label: 'teste');
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(state.busy, isTrue);

      state.cancel();
      await execucao;

      expect(state.outcome, RunOutcome.cancelled);
      expect(state.busy, isFalse);
    } finally {
      tmp.deleteSync(recursive: true);
    }
  }, timeout: const Timeout(Duration(seconds: 20)));
}
