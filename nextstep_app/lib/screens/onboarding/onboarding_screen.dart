import 'package:flutter/material.dart';

import '../../routes/app_router.dart';
import '../../widgets/brand_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  final pages = const [
    (Icons.task_alt_rounded, 'Plan your day', 'Create tasks, set priorities, and keep reminders close.'),
    (Icons.directions_bike_rounded, 'Track every ride', 'Record live routes, distance, speed, and calories.'),
    (Icons.emoji_events_rounded, 'Hit fitness goals', 'Follow steps, hydration, calories, and daily streaks.'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: const Text('Skip')),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                onPageChanged: (value) => setState(() => page = value),
                itemCount: pages.length,
                itemBuilder: (_, index) {
                  final item = pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BrandLogo(size: 76),
                        const SizedBox(height: 44),
                        Icon(item.$1, size: 110, color: scheme.primary),
                        const SizedBox(height: 28),
                        Text(item.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 12),
                        Text(item.$3, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 16)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: page == i ? 28 : 8,
                height: 8,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: page == i ? scheme.primary : scheme.outlineVariant, borderRadius: BorderRadius.circular(99)),
              )),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                onPressed: page == pages.length - 1 ? _finish : () => controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
                child: Text(page == pages.length - 1 ? 'Get started' : 'Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _finish() => Navigator.pushReplacementNamed(context, AppRoute.login);
}
