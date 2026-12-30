import 'dart:convert';
import 'dart:io';

import 'package:finwise_app/widgets/finwise_app_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AIO-254: master SVG app icon and manifest exist with valid structure', () {
    final svgFile = File('assets/icons/finwise_app_icon.svg');
    final manifestFile = File('assets/icons/icon_manifest.json');

    expect(svgFile.existsSync(), isTrue);
    expect(manifestFile.existsSync(), isTrue);

    final svg = svgFile.readAsStringSync();
    expect(svg, contains('viewBox="0 0 1024 1024"'));
    expect(svg, contains('<svg'));
    expect(svg, contains('</svg>'));

    final manifest = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    expect(manifest['appName'], 'FinWise');
    expect(manifest['masterAsset'], 'assets/icons/finwise_app_icon.svg');
    final targets = manifest['targets'] as Map<String, dynamic>;
    expect(targets.containsKey('android'), isTrue);
    expect(targets.containsKey('ios'), isTrue);
    expect(targets.containsKey('webPwa'), isTrue);
  });

  testWidgets('AIO-254: FinWiseAppIconBadge renders cleanly at compact and large sizes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FinWiseAppIconBadge(size: 32),
              FinWiseAppIconBadge(size: 128),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(FinWiseAppIconBadge), findsNWidgets(2));
    expect(find.byIcon(Icons.auto_awesome), findsNWidgets(2));
    expect(tester.getSize(find.byType(FinWiseAppIconBadge).first), const Size(32, 32));
    expect(tester.getSize(find.byType(FinWiseAppIconBadge).last), const Size(128, 128));
  });
}
