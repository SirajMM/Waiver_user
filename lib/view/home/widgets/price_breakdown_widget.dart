import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Fare card: amount, discount and the total to pay.
///
/// With [collapsible] set, only the "To pay" line shows until the user taps
/// the card, which reveals (or hides again) the amount and discount. The ride
/// sheet uses this to stay short; other screens keep the full breakdown.
class PriceBreakdownWidget extends StatefulWidget {
  final String amount;
  final String discount;
  final String totalPayable;

  /// Whether the amount and discount start hidden behind a tap.
  final bool collapsible;

  const PriceBreakdownWidget({
    Key? key,
    required this.amount,
    required this.discount,
    required this.totalPayable,
    this.collapsible = false,
  }) : super(key: key);

  @override
  State<PriceBreakdownWidget> createState() => _PriceBreakdownWidgetState();
}

class _PriceBreakdownWidgetState extends State<PriceBreakdownWidget> {
  bool _expanded = false;

  bool get _showsDetails => !widget.collapsible || _expanded;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: widget.collapsible ? 10.sp : 12.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(12.sp),
        border: Border.all(
          color: context.theme.dividerColor.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        alignment: Alignment.bottomCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_showsDetails) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Amount",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    "₹ ${widget.amount}",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: context.theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Discount",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                    ),
                  ),
                  Text(
                    "-₹ ${widget.discount}",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.sp),
                child: Container(
                  height: 1,
                  width: double.infinity,
                  color: context.theme.dividerColor.withValues(alpha: 0.5),
                ),
              ),
            ],
            Row(
              children: [
                Text(
                  "To pay",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: context.theme.textTheme.bodyLarge?.color,
                  ),
                ),
                const Spacer(),
                Text(
                  "₹ ${widget.totalPayable}",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: context.theme.textTheme.bodyLarge?.color,
                  ),
                ),
                if (widget.collapsible) ...[
                  SizedBox(width: 6.sp),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 20.sp,
                    color: context.theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );

    if (!widget.collapsible) return card;

    return Semantics(
      button: true,
      expanded: _expanded,
      hint: _expanded ? 'Hide fare details' : 'Show fare details',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _expanded = !_expanded),
        child: card,
      ),
    );
  }
}
