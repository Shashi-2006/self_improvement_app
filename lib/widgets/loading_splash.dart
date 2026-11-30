// Loading splash — the branded loading state used while the app restores
// the saved data and session. Same look as the web splash in
// web/index.html (emerald mark, app name, tagline, spinning ring), so the
// launch feels like one continuous screen instead of a blank spinner.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LoadingSplash extends StatelessWidget {
  const LoadingSplash({super.key, this.message = 'Loading your habits…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppTheme.emerald,
                borderRadius: BorderRadius.circular(22),
                boxShadow: AppTheme.cardShadow(context),
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Self-Improvement',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Turn a good habit into a hobby.',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: AppTheme.emerald,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
