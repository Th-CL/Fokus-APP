import 'dart:async';

import 'package:flutter/foundation.dart';

class TimerViewModel extends ChangeNotifier {
  bool isPlaying = false;
  Timer? timer;
  Duration duration = Duration.zero;
  Duration initialDuration = Duration.zero;

  void startTimer(int initialMinutes, ValueNotifier<bool> isPausedNotifier) {
    if (isPlaying) return;
    
    isPlaying = true;
    initialDuration = Duration(minutes: initialMinutes);
    // Começar do 0
    duration = Duration.zero;
    
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (isPausedNotifier.value) return;

      if (duration.inSeconds < initialDuration.inSeconds) {
        duration = Duration(seconds: duration.inSeconds + 1);
        notifyListeners();
      } else {
        stopTimer();
      }
    });
    
    notifyListeners();
  }

  void stopTimer() {
    isPlaying = false;
    timer?.cancel();
    timer = null;
    notifyListeners();
  }

  void continueTimer(int initialMinutes, ValueNotifier<bool> isPausedNotifier) {
    if (isPlaying) return;
    
    isPlaying = true;
    initialDuration = Duration(minutes: initialMinutes);
    // NÃO resetar duration - continuar de onde parou
    
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (isPausedNotifier.value) return;

      if (duration.inSeconds < initialDuration.inSeconds) {
        duration = Duration(seconds: duration.inSeconds + 1);
        notifyListeners();
      } else {
        stopTimer();
      }
    });
    
    notifyListeners();
  }

  void resetTimer(int initialMinutes) {
    stopTimer();
    duration = Duration.zero;
    initialDuration = Duration(minutes: initialMinutes);
    notifyListeners();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

