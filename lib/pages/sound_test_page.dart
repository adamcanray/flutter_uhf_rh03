import 'package:flutter/material.dart';
import '../utils/utils.dart';

class SoundTestPage extends StatelessWidget {
  const SoundTestPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.translate('soundTestTitle'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Test Sound Effects',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    SoundService.getInstance().playBeep();
                    ToastService.showSuccess(
                      context,
                      context.translate('beepSoundPlayed'),
                    );
                  },
                  icon: const Icon(Icons.adjust),
                  label: Text(context.translate('beep')),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    SoundService.getInstance().playSuccess();
                    ToastService.showSuccess(
                      context,
                      context.translate('successSoundPlayed'),
                    );
                  },
                  icon: const Icon(Icons.check_circle),
                  label: Text(context.translate('success')),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                SoundService.getInstance().playError();
                ToastService.showError(
                  context,
                  context.translate('errorSoundPlayed'),
                );
              },
              icon: const Icon(Icons.error),
              label: Text(context.translate('error')),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
