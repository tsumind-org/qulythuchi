// Kiểu phẳng (ADR-0074 của bộ quy ước): hộp thoại, menu, tấm đáy, nút nổi và thông báo không đổ bóng; lớp nổi có viền.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qulythuchi/theme/app_theme.dart';

void main() {
  for (final b in Brightness.values) {
    testWidgets('không lớp nào đổ bóng (${b.name})', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(b),
          home: Builder(
            builder: (context) => Scaffold(
              floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(title: Text('Hộp thoại')),
                    ),
                    child: const Text('Mở hộp'),
                  ),
                  PopupMenuButton<int>(
                    itemBuilder: (_) => const [PopupMenuItem(value: 1, child: Text('Mục một'))],
                    child: const Text('Mở menu'),
                  ),
                  TextButton(
                    onPressed: () =>
                        showModalBottomSheet<void>(context: context, builder: (_) => const Text('Tấm đáy')),
                    child: const Text('Mở tấm'),
                  ),
                  TextButton(
                    onPressed: () =>
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thông báo'))),
                    child: const Text('Mở thông báo'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      // Lớp Material gần nhất bọc nội dung phải nằm phẳng; lớp nổi phải có viền để tách khỏi nền.
      void kiem(Finder noiDung, {bool vien = true}) {
        final m = tester
            .widgetList<Material>(find.ancestor(of: noiDung, matching: find.byType(Material)))
            .firstWhere((m) => m.type != MaterialType.transparency);
        expect(m.elevation, 0, reason: '$noiDung');
        if (vien) expect((m.shape! as RoundedRectangleBorder).side.style, BorderStyle.solid, reason: '$noiDung');
      }

      kiem(find.byIcon(Icons.add), vien: false);
      for (final (nut, noiDung) in [('Mở hộp', 'Hộp thoại'), ('Mở menu', 'Mục một'), ('Mở tấm', 'Tấm đáy')]) {
        await tester.tap(find.text(nut));
        await tester.pumpAndSettle();
        kiem(find.text(noiDung));
        await tester.tapAt(const Offset(790, 5));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Mở thông báo'));
      await tester.pumpAndSettle();
      kiem(find.text('Thông báo'), vien: false);
    });
  }
}
