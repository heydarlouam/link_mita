import 'package:flutter/material.dart';

void main() => runApp(new MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return new MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stack Demo',
      home: new StackDemo(),
    );
  }
}

class StackDemo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [

            _widget_leftii('left', 10),
Text('data')
          ],
        ),
      ),
    );
  }
}

Widget _widget_leftii(String align, double size) {
  return SizedBox(
    height: 220.0 + 100.0 + 20.0, // ارتفاع مستطیل + ارتفاع دایره + فاصله 20 پیکسلی
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          height: 220.0,
          color: Colors.orange,
          child: Center(child: Text('Background image goes here')),
        ),
        Positioned(
          left: size,
          bottom: -100.0, // کل دایره بیرون بزند
          child: Container(
            height: 100.0,
            width: 100.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green,
            ),
          ),
        ),
      ],
    ),
  );
}
Widget _widget_left(String align, double size) {
  return Stack(
    alignment: Alignment.center,
    children: <Widget>[
      // background image and bottom contents
      Container(
        height: 220.0,
        color: Colors.orange,
        child: Center(child: Text('Background image goes here')),
      ),
      // Profile image
      Positioned(
        left: size,
        bottom: 15.0, // (background container size) - (circle height / 2)
        child: Container(
          height: 100.0,
          width: 100.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
          ),
        ),
      ),
    ],
  );
}

Widget _widget_right(String align, double size) {
  return Stack(
    alignment: Alignment.center,
    children: <Widget>[
      // background image and bottom contents
      Container(
        height: 220.0,
        color: Colors.orange,
        child: Center(child: Text('Background image goes here')),
      ),
      // Profile image
      Positioned(
        right: size,
        bottom: 15.0, // (background container size) - (circle height / 2)
        child: Container(
          height: 100.0,
          width: 100.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
          ),
        ),
      ),
    ],
  );
}

Widget _widget_center(String align, double size) {
  return Stack(
    alignment: Alignment.center,
    children: <Widget>[
      // background image and bottom contents
      Container(
        height: 220.0,
        color: Colors.orange,
        child: Center(child: Text('Background image goes here')),
      ),
      // Profile image
      Positioned(
        bottom: 15.0, // (background container size) - (circle height / 2)
        child: Container(
          height: 100.0,
          width: 100.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.green,
          ),
        ),
      ),
    ],
  );
}
