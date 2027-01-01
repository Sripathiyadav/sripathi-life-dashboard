import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/rules/dates.dart';
import '../domain/rules/streak_rules.dart';
import '../shared/widgets/app_page.dart';
import '../shared/widgets/list_widgets.dart';
import '../shared/widgets/sheet.dart';
import 'app_controller.dart';
import 'app_router.dart';
import 'theme/app_theme.dart';

/// The top of a wide screen: the name and the streak, the menu, and the date.
class LaptopHeader extends ConsumerWidget {
  const LaptopHeader({super.key, required this.path, required this.onOpen});

  /// The address of the open page.
  final String path;
  final ValueChanged<AppDestination> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(appControllerProvider).today;
    final isNarrow = MediaQuery.sizeOf(context).width < 1240;
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppPage.maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppPage.sidePadding(context),
              vertical: 22,
            ),
            child: Row(
              spacing: AppSpace.m,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _Brand(showsName: !isNarrow, size: 16),
                  ),
                ),
                _Menu(path: path, onOpen: onOpen),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      isNarrow ? _shortToday(today) : longDate(today),
                      style: AppText.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The top of every page on a phone.
class PhoneHeader extends ConsumerWidget {
  const PhoneHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.m),
    child: Row(
      spacing: AppSpace.s,
      children: [
        const Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: _Brand(showsName: true, size: 13),
          ),
        ),
        Text(
          _shortToday(ref.watch(appControllerProvider).today),
          style: AppText.strong,
        ),
      ],
    ),
  );
}

/// "Fri, 1 Jan".
String _shortToday(String today) =>
    '${longDate(today).substring(0, 3)}, ${shortDate(today)}';

/// The logo, the name and the streak. A tap on the streak explains it.
class _Brand extends ConsumerWidget {
  const _Brand({required this.showsName, required this.size});

  final bool showsName;

  /// The text size of the streak.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(appControllerProvider).streak;
    final style = AppText.body.copyWith(
      fontSize: size,
      color: AppColors.textMuted,
    );
    return Row(
      spacing: AppSpace.m,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.accentFill,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.bolt_outlined,
            size: 21,
            color: AppColors.onAccent,
          ),
        ),
        if (showsName) Text('Sri OS', style: AppText.title),
        Container(width: 1, height: 34, color: AppColors.line),
        Semantics(
          button: true,
          label: 'Streak: $streak ${streak == 1 ? 'day' : 'days'}',
          excludeSemantics: true,
          onTap: () => openStreak(context),
          child: InkWell(
            onTap: () => openStreak(context),
            borderRadius: BorderRadius.circular(AppSpace.s),
            child: SizedBox(
              height: 34,
              child: Row(
                spacing: AppSpace.xs,
                children: [
                  Icon(
                    Icons.local_fire_department_outlined,
                    size: size + 5,
                    color: AppColors.accent,
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$streak',
                          style: TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: ' day streak'),
                      ],
                    ),
                    style: style,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the streak is made of, and what covers a missed day.
void openStreak(BuildContext context) => openSheet(context, (_, ref) {
  final data = ref.watch(appControllerProvider);
  return SheetContent(
    title: 'Your streak',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.l,
      children: [
        RowList([
          ListRow('Days in a row', end: '${data.streak}'),
          ListRow(
            'Freeze days left this month',
            end: '${freezeDaysLeft(data.frozenDays, data.today)}',
          ),
          ListRow('Skip passes', end: '${data.skipPasses.left}'),
          ListRow(
            'Active days to the next pass',
            end: '${daysPerSkipPass - data.skipPasses.days}',
          ),
        ]),
        Text(_streakHelp, style: AppText.body),
      ],
    ),
  );
});

const _streakHelp =
    'A day counts when you pick a kind of day or tick a to-do.\n\n'
    'A freeze day covers a missed day by itself. You get '
    '$freezeDaysPerMonth every month.\n\n'
    'Every $daysPerSkipPass active days earn a skip pass. It covers a '
    'missed day when the freeze days are used up.\n\n'
    'Without either, a missed day only takes $lostPerMissedDay off your '
    'streak.';

/// The pages in one capsule. The ones behind "More" open in a menu.
class _Menu extends StatelessWidget {
  const _Menu({required this.path, required this.onOpen});

  final String path;
  final ValueChanged<AppDestination> onOpen;

  @override
  Widget build(BuildContext context) {
    final behindMore = [
      for (final page in moreDestinations)
        if (!page.isInLaptopMenu) page,
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadow.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xs),
        child: Row(
          spacing: AppSpace.xs,
          children: [
            for (final page in [
              ...mainDestinations,
              ...moreDestinations.where((page) => page.isInLaptopMenu),
            ])
              _MenuItem(
                label: page.label,
                isSelected: page.path == path,
                onTap: () => onOpen(page),
              ),
            MenuAnchor(
              alignmentOffset: const Offset(0, AppSpace.m),
              style: MenuStyle(
                backgroundColor: WidgetStatePropertyAll(AppColors.card),
                surfaceTintColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.all(AppSpace.s),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpace.l),
                    side: BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              menuChildren: [
                for (final page in behindMore)
                  MenuItemButton(
                    onPressed: () => onOpen(page),
                    leadingIcon: Icon(
                      page.icon,
                      size: 21,
                      color: page.path == path
                          ? AppColors.accent
                          : AppColors.textMuted,
                    ),
                    style: MenuItemButton.styleFrom(
                      minimumSize: const Size(200, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.box),
                      ),
                    ),
                    child: Text(
                      page.label,
                      style: AppText.body.copyWith(
                        fontFamily: AppTheme.font,
                        color: page.path == path ? AppColors.accent : null,
                      ),
                    ),
                  ),
              ],
              builder: (context, menu, _) => _MenuItem(
                label: 'More',
                icon: Icons.expand_more,
                isSelected: behindMore.any((page) => page.path == path),
                onTap: () => menu.isOpen ? menu.close() : menu.open(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.accent : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.tint : Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
              child: Row(
                spacing: AppSpace.xs,
                children: [
                  Text(
                    label,
                    style: AppText.body.copyWith(
                      color: color,
                      fontWeight: isSelected ? FontWeight.w600 : null,
                    ),
                  ),
                  if (icon != null) Icon(icon, size: 16, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
