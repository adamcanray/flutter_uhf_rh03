import 'package:flutter/material.dart';
import '../utils/utils.dart';

class SoundTestPage extends StatelessWidget {
  const SoundTestPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sound Test')),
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
                    ToastService.showSuccess(context, 'Beep sound played');
                  },
                  icon: const Icon(Icons.adjust),
                  label: const Text('Beep'),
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
                    ToastService.showSuccess(context, 'Success sound played');
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Success'),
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
                ToastService.showError(context, 'Error sound played');
              },
              icon: const Icon(Icons.error),
              label: const Text('Error'),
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
