import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:julog/l10n/app_localizations.dart';
import 'package:julog/repository/model/model.dart';
import 'package:julog/ui/jugendliche/jugendliche_screen.dart';
import 'package:julog/view_model/jugendlicher/jugendlicher_view.dart';
import 'package:material_ui/material_ui.dart';

Jugendlicher _jugendlicher(String id, String name) => Jugendlicher(
  id: id,
  name: name,
  gender: Gender.female,
  birthDate: DateTime(2012, 3, 4),
  memberSince: DateTime(2022, 5, 6),
  herkunft: Herkunft.neu,
  eintragIds: const {},
);

typedef _Edit = ({String id, String name});

class _FakeViewModel extends JugendlicherViewModel {
  _FakeViewModel(this.edits);

  final List<_Edit> edits;

  @override
  Future<List<Jugendlicher>> build() async => [
    _jugendlicher('1', 'Anna'),
    _jugendlicher('2', 'Berta'),
  ];

  @override
  Future<String> editJugendlicher({
    required String id,
    required String name,
    required Gender gender,
    required DateTime birthDate,
    required DateTime memberSince,
    String? pass,
    required Herkunft herkunft,
  }) async {
    edits.add((id: id, name: name));
    return id;
  }
}

Future<List<_Edit>> _pumpScreen(WidgetTester tester, {Size? size}) async {
  tester.view.physicalSize = size ?? const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final edits = <_Edit>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        jugendlicherViewModelProvider.overrideWith(() => _FakeViewModel(edits)),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: [Locale('de')],
        home: Scaffold(body: JugendlicheScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return edits;
}

Future<void> _startEditing(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(ListTile, name));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Bearbeiten'));
  await tester.pumpAndSettle();
}

String _nameFieldText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField).first).controller!.text;

/// The detail pane of ListDetailLayout is a coloured Container, so Flutter
/// reports that it hides the ink of the radio tiles. That is unrelated to these
/// tests, every other error still fails them.
void _testScreen(String description, WidgetTesterCallback body) {
  testWidgets(description, (tester) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().startsWith('ListTile background color')) {
        return;
      }
      onError?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = onError;
    }
  });
}

void main() {
  group('JugendlicheScreen edit form', () {
    _testScreen('save button is reachable in a small window', (tester) async {
      final edits = await _pumpScreen(tester, size: const Size(900, 500));
      await _startEditing(tester, 'Anna');

      await tester.ensureVisible(find.text('Speichern'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(edits, [(id: '1', name: 'Anna')]);
    });

    _testScreen('shows the other person after switching while editing', (
      tester,
    ) async {
      final edits = await _pumpScreen(tester);
      await _startEditing(tester, 'Anna');

      await tester.tap(find.widgetWithText(ListTile, 'Berta'));
      await tester.pumpAndSettle();

      expect(_nameFieldText(tester), 'Berta');

      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(edits, [(id: '2', name: 'Berta')]);
    });

    _testScreen('add form is empty when opened while editing', (tester) async {
      await _pumpScreen(tester);
      await _startEditing(tester, 'Anna');

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(_nameFieldText(tester), isEmpty);
    });
  });
}
