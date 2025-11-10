import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      backgroundColor: Colors.black,
      body: MatrixEffect(),
    ),
  ));
}

class MatrixEffect extends StatefulWidget {
  @override
  _MatrixEffectState createState() => _MatrixEffectState();
}

class _MatrixEffectState extends State<MatrixEffect> {
  List<Widget> _verticalLines = [];
  Timer? timer;
  bool showLogo = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ..._verticalLines,
        if (showLogo) _FadingLogo(),
      ],
    );
  }

  void _startTimer() {
    timer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      setState(() {
        _verticalLines.add(_getVerticalTextLine(context));
      });

      if (timer.tick > 30) {
        setState(() {
          showLogo = true;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Widget _getVerticalTextLine(BuildContext context) {
    return Positioned(
      left: Random().nextDouble() * MediaQuery.of(context).size.width,
      top: 0,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height,
        ),
        child: VerticalTextLine(
          speed: 5 + Random().nextDouble() * 5,
          maxLength: (MediaQuery.of(context).size.height ~/ 24).clamp(5, 25),
        ),
      ),
    );
  }
}

class VerticalTextLine extends StatefulWidget {
  final double speed;
  final int maxLength;

  VerticalTextLine({this.speed = 10.0, this.maxLength = 30});

  @override
  _VerticalTextLineState createState() => _VerticalTextLineState();
}

class _VerticalTextLineState extends State<VerticalTextLine> {
  List<String> _characters = [];
  Timer? timer;
  int whiteIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    timer = Timer.periodic(Duration(milliseconds: (1000 ~/ widget.speed)), (timer) {
      final _random = Random();
      String element = (_random.nextBool()) ? "0" : "1";

      setState(() {
        _characters.add(element);
        if (_characters.length > widget.maxLength) {
          _characters.removeAt(0);
        }

        whiteIndex++;
        if (whiteIndex >= _characters.length) {
          whiteIndex = 0;
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: SingleChildScrollView(  // Allows content to scroll if needed
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _characters.asMap().entries.map((entry) {
            int index = entry.key;
            String char = entry.value;

            Color textColor = (index == whiteIndex)
                ? Colors.white
                : Colors.green.withOpacity(1 - (index / _characters.length));

            return Text(
              char,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _FadingLogo extends StatefulWidget {
  @override
  __FadingLogoState createState() => __FadingLogoState();
}

class __FadingLogoState extends State<_FadingLogo> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: 3));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Image.asset(
            "assets/images/nigeriawhite.png",
            width: 200,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
