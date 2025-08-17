import 'package:cairo_metro/models/route_details.dart';
import 'package:flutter/material.dart';


class RouteDetailsPage extends StatelessWidget {
  final RouteDetails details;
  const RouteDetailsPage({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    const double spacing = 70;
    const double startY = 50;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metro Route'),
        backgroundColor: Color(0xFFFBC02D),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 20),
        itemCount: details.path.length,
        itemBuilder: (context, index) {
          return SizedBox(
            height: spacing,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (index < details.path.length - 1)
                  Positioned(
                    top: spacing / 2,
                    child: Container(
                      width: 4,
                      height: spacing,
                      color: Color(0xFFF9A825),
                    ),
                  ),

                Positioned(
                  top: spacing / 2 - 10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF9A825),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: 50,
                  child: Text(
                    details.path[index],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF000000),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: details.direction.isEmpty
          ? null
          : Container(
              color: Color(0xFFFFF9C4),
              padding: const EdgeInsets.all(16),
              child: Text(
                'Direction: ${details.direction}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
            ),
    );
  }
}
