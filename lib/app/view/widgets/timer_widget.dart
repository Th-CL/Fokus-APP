import 'package:flutter/material.dart';

import 'package:fokus/app/shared/utils/app_config.dart';
import 'package:fokus/app/view_model/timer_view_model.dart';

class TimerWidget extends StatefulWidget {
  final int initialMinutes;

  const TimerWidget({super.key, required this.initialMinutes});

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  final timerViewModel = TimerViewModel();
  final isPausedNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
  }

@override
  void dispose() {
    super.dispose();
    timerViewModel.stopTimer();
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 40),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.fromRGBO(20, 68, 128, 0.5),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xff144480), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Timer

          AnimatedBuilder(animation: timerViewModel, builder: (context, child) {
            final duration = timerViewModel.duration;
          return Text(
            "${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}",
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'monospace',
            ),
          );
          }), 
          const SizedBox(height: 40),

          // Botões de controle
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ListenableBuilder(
              listenable: timerViewModel,
              builder: (context, child) {
                final isPlaying = timerViewModel.isPlaying;
                return ElevatedButton(
                  onPressed: () {
                    if (isPlaying) {
                      // Parar completamente e resetar para 00:00
                      timerViewModel.stopTimer();
                      timerViewModel.resetTimer(widget.initialMinutes); // Reset para 00:00
                      isPausedNotifier.value = false; // Reset pause state
                    } else {
                      // Iniciar do zero
                      timerViewModel.resetTimer(widget.initialMinutes); // Reset para 00:00
                      timerViewModel.startTimer(widget.initialMinutes, isPausedNotifier);
                      isPausedNotifier.value = false; // Reset pause state
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPlaying ? Colors.red : AppConfig.buttonColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(isPlaying ? Icons.stop : Icons.play_arrow, color: AppConfig.backgroundColor),
                      const SizedBox(width: 10),
                      Text(
                        isPlaying ? "Parar" : "Iniciar",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConfig.backgroundColor,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Botão Pause/Continue (aparece quando timer está rodando ou pausado)
          ValueListenableBuilder(
            valueListenable: isPausedNotifier,
            builder: (context, isPaused, child) {
              return ListenableBuilder(
                listenable: timerViewModel,
                builder: (context, child) {
                  final isPlaying = timerViewModel.isPlaying;
                  
                  // Só mostra o botão se o timer estiver rodando OU se estiver pausado
                  if (!isPlaying && !isPaused) {
                    return SizedBox.shrink();
                  }
                  
                  return Column(
                    children: [
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isPlaying) {
                              // Pausar o timer
                              timerViewModel.stopTimer();
                              isPausedNotifier.value = true;
                            } else if (isPaused) {
                              // Continuar o timer de onde parou (SEM resetar)
                              timerViewModel.continueTimer(widget.initialMinutes, isPausedNotifier);
                              isPausedNotifier.value = false;
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPaused ? Colors.green : Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isPaused ? Icons.play_arrow : Icons.pause, 
                                color: Colors.white
                              ),
                              const SizedBox(width: 10),
                              Text(
                                isPaused ? "Continuar" : "Pausar",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          )
        ],
      ),
    );
  }
}

