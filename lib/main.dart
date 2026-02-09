import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Number Generator',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.blueAccent.shade700),
      ),

      home: const MyHomePage(title: 'Random Number Generator'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with SingleTickerProviderStateMixin {
int _counter =0;
List<int> _stats = List.filled(10, 0);
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  void _generateRandomNumber() {
    if (_controller.isAnimating){return;}
    setState(() {
      _counter = Random().nextInt(9) + 1;
      _stats[_counter]++;
    });

    // Start the rotation animation
    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.blueAccent[200],
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent[700],
        foregroundColor: Colors.white,
        leading: IconButton(
            onPressed: () {},
            icon: Icon(Icons.home_outlined)),
        title: Text(widget.title),
      ),
      body: Center(

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget> [
        RotationTransition(
        turns: _controller,
        child: Text(
            _counter==0 ? "" : '$_counter',
              style: const TextStyle(fontSize: 80,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
        ),
      ),
      ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                onPressed: _generateRandomNumber,
                child: const Text('Generate')
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                child: const Text('View Statistics'),
              onPressed: () async {
                // We 'await' the result from the Second Screen
                final didReset = await Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SecondScreen(stats: _stats)),
                );

                // If the user clicked reset, clear the counter on the Home Screen
                if (didReset == true) {
                  setState(() {
                    _counter = 0;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );

  }
}


class SecondScreen extends StatefulWidget {
  final List<int> stats;

  const SecondScreen({Key? key, required this.stats}) : super(key: key);

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
bool _wasReset = false;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold
      (
      backgroundColor: Colors.blueAccent[200],
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent[700],
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_sharp, color: Colors.white), // Custom icon
          onPressed: () => Navigator.pop(context, true),
        ),

        title: const Text('Statistics', style: TextStyle(color: Colors.white)),

      ),
      body: Column (
        children: [
          Expanded(
            child:Center(
          child: ListView.builder(
            shrinkWrap: true,
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        itemCount:9,
        itemBuilder: (context, index) {
          int number = index + 1;
          int count = widget.stats[number];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Number $number',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  '$count times',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
          );
        },


      ),
            ),
          ),
    ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                onPressed :() {
                  setState(() {
                    widget.stats.fillRange(0, widget.stats.length, 0);
                    _wasReset = true;
                  });
                },
                child: const Text('Reset')
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Back to Home')
            ),
          ],
        ),
      ),
    );
  }
}