import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';


// constants for the app
const Color kAppBarColor = Color(0xFF147CD3);
  const Color kBodyColor = Color(0xFF2196F3);
    const Color kButtonColor = Color(0xFF147CD3);
  const Color kTextColor = Colors.white;

const TextStyle kMainNumberStyle = TextStyle(
  fontSize: 100,
    color: kTextColor,
);

const TextStyle kStatStyle = TextStyle(
    fontSize: 20,
    color: kTextColor,
  );

  const TextStyle kAppBarTextStyle = TextStyle(
    color: kTextColor,
    fontSize: 18,
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Number Generator',
      theme: ThemeData(
        scaffoldBackgroundColor: kBodyColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: kAppBarColor,
          centerTitle: true,
          titleTextStyle: kAppBarTextStyle,
          foregroundColor: kTextColor,
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kButtonColor,
            foregroundColor: kTextColor,
            textStyle: const TextStyle(fontSize: 16),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0),
            ),
          ),

        ),
        colorScheme: ColorScheme.fromSeed(seedColor: kAppBarColor),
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
  late AnimationController _controller;
  int _counter =0;
  //Map help (chatgpt)
  Map<int, int> _statsMap = {1:0, 2:0, 3:0, 4:0, 5:0, 6:0, 7:0, 8:0, 9:0};

// animation help from slate - exercises-flutter4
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
    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _counter = Random().nextInt(9) + 1;
      });

      if (!_controller.isAnimating) {
        timer.cancel();
        setState(() {

          _statsMap[_counter] = (_statsMap[_counter] ?? 0) + 1;
        });
      }
    });

    _controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.blueAccent[200],
      extendBodyBehindAppBar: true,
      appBar: AppBar(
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
              style: kMainNumberStyle,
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
                onPressed: _generateRandomNumber,
                child: const Text('Generate')
            ),
            const SizedBox(height: 12),
            ElevatedButton(
                child: const Text('View Statistics'),
              onPressed: () async {
                // We 'await' the result from the Second Screen
                final didReset = await Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => SecondScreen(stats: _statsMap)),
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

// multiple screen help from slate - exercises-flutter3
class SecondScreen extends StatefulWidget {
  final Map<int, int> stats;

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
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_sharp, color: Colors.white),
          onPressed: () => Navigator.pop(context, _wasReset),
        ),

        title: const Text('Statistics', style: TextStyle(color: Colors.white)),

      ),
      body: Column (
        children: [
          Expanded(
            child:Center(
              //Help from flutter web resource(https://api.flutter.dev/flutter/
              // widgets/ListView/ListView.builder.html)
          child: ListView.builder(
            shrinkWrap: true,
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        itemCount:9,
        itemBuilder: (context, index) {
          int number = index + 1;
          int count = widget.stats[number] ??0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Number $number',
                  style: kStatStyle,
                ),
                Text(
                  '$count times',
                  style: kStatStyle,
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
                onPressed :() {
                  setState(() {
                    widget.stats.updateAll((key, value) => 0);
                    _wasReset = true;
                  });
                },
                child: const Text('Reset')
            ),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, _wasReset),
                child: const Text('Back to Home')
            ),
          ],
        ),
      ),
    );
  }
}