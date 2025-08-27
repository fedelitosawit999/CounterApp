import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const PressCounterApp());
}

class PressCounterApp extends StatelessWidget {
  const PressCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Press Counter',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        
      ),
      home: const CounterScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int _counter = 0;
  int _timeLimit = 10; // seconds
  int _remainingTime = 0;
  bool _isCounting = false;
  Timer? _timer;
  final List<DateTime> _pressTimes = [];

  void _startCounter() {
    setState(() {
      _counter = 0;
      _remainingTime = _timeLimit;
      _isCounting = true;
      _pressTimes.clear();
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingTime--;
        if (_remainingTime <= 0) {
          _stopCounter();
        }
      });
    });
  }

  void _stopCounter() {
    _timer?.cancel();
    setState(() {
      _isCounting = false;
    });
  }

  void _resetCounter() {
    _timer?.cancel();
    setState(() {
      _counter = 0;
      _remainingTime = _timeLimit;
      _isCounting = false;
      _pressTimes.clear();
    });
  }

  void _incrementCounter() {
    if (_isCounting) {
      setState(() {
        _counter++;
        _pressTimes.add(DateTime.now());
      });
    }
  }

  double _getPressesPerSecond() {
    if (_pressTimes.length < 2) return _counter.toDouble();
    
    final firstPress = _pressTimes.first;
    final lastPress = _pressTimes.last;
    final totalSeconds = lastPress.difference(firstPress).inSeconds;
    
    return totalSeconds > 0 ? _counter / totalSeconds : _counter.toDouble();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header
              Text(
                'PRESS COUNTER',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 30),

              // Timer and Counter Display
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Timer Circle
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: _remainingTime / _timeLimit,
                            strokeWidth: 8,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _isCounting ? Colors.blue : Colors.green,
                            ),
                          ),
                        ),
                        Text(
                          '$_remainingTime',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Counter Display
                    Text(
                      '$_counter',
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Text(
                      'presses',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Stats
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Speed', '${_getPressesPerSecond().toStringAsFixed(1)}/s'),
                    _buildStat('Time', '$_timeLimit s'),
                    _buildStat('Total', '$_counter'),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.refresh,
                    label: 'Reset',
                    color: Colors.red,
                    onPressed: _resetCounter,
                  ),
                  
                  _buildMainButton(),
                  
                  _buildActionButton(
                    icon: Icons.settings,
                    label: 'Time',
                    color: Colors.orange,
                    onPressed: _showTimeSettings,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMainButton() {
    return GestureDetector(
      onTap: _isCounting ? _incrementCounter : _startCounter,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: _isCounting ? Colors.blue : Colors.green,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (_isCounting ? Colors.blue : Colors.green).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          _isCounting ? Icons.touch_app : Icons.play_arrow,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }

  void _showTimeSettings() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Time Limit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _timeLimit.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '$_timeLimit seconds',
                onChanged: (value) {
                  setState(() {
                    _timeLimit = value.toInt();
                    _remainingTime = _timeLimit;
                  });
                },
              ),
              Text(
                '$_timeLimit seconds',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}