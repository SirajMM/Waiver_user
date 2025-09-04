import 'package:flutter/material.dart';

import '../../../core/colors/app_colors.dart';

class TooltipContainer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.yellow230,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 6,
                offset: Offset(2, 2),
              ),
            ],
          ),
          child: Text(
            'Fetching current location',
            style: TextStyle(color: AppColors.grey93),
          ),
        ),
        CustomPaint(
          size: Size(10, 20), // Triangle size
          painter: RightTrianglePainter(),
        ),
      ],
    );
  }
}

class RightTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()..color = Colors.black54;
    final trianglePaint = Paint()..color = AppColors.yellow230;

    final shadowPath = Path()
      ..moveTo(1, 1)
      ..lineTo(size.width + 3, size.height / 2 + 2)
      ..lineTo(1, size.height + 2)
      ..close();

    final trianglePath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(shadowPath, shadowPaint);
    canvas.drawPath(trianglePath, trianglePaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
