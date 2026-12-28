import 'package:dropora/core/theme/app_theme.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('reusable UI components render in light and dark themes', (
    WidgetTester tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: ListView(
            children: [
              SectionHeader(
                title: 'Components',
                subtitle: 'Shared widgets',
                actionLabel: 'See all',
                onActionPressed: () => tapped = true,
              ),
              const StatusBadge(label: 'Ready', tone: BadgeTone.success),
              const AppTextField(
                label: 'Title',
                hintText: 'Enter title',
              ),
              PrimaryButton(
                label: 'Continue',
                onPressed: () => tapped = true,
              ),
              const EmptyStateView(
                icon: Icons.inbox_outlined,
                title: 'Empty',
                description: 'Nothing here yet.',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Components'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Empty'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    expect(tapped, isTrue);
  });
}
