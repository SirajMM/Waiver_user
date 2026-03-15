import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import '../../../backend/model/my_rides/my_rides_model.dart';
import '../../../controller/my_rides/my_rides_controller.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/constrains/app_constants.dart';
import '../../../core/widgets/app_network_image.dart';
import '../my_rides_receipt.dart';

class MyRideWidget extends StatelessWidget {
  final Result item;

  const MyRideWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final MyRidesController controller = Get.find();

    String formatISTTime(String startTime) {
      DateTime dateTime = DateTime.parse(startTime).toLocal();
      return DateFormat('d MMM yyyy \'at\' h:mm a').format(dateTime);
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(16.sp),
        border: Border.all(
          color: context.theme.dividerColor.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          // ── Header ──────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.all(16.sp),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppNetworkImage(
                  imageUrl: item.driverProfileImage ?? "",
                  height: 44.sp,
                  radius: 22.sp,
                ),
                SizedBox(width: 12.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (item.driver?.isEmpty ?? true) ? "Driver Name Not Available" : item.driver!,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: context.theme.textTheme.bodyLarge?.color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.sp),
                      Row(
                        children: [
                          _TypePill(
                            label:
                                '${item.driverType == DriverTypes.chauffeur ? 'Chauffeur' : 'Driver'} · ${item.rideType == "ONE" ? "One way" : "Round trip"}',
                          ),
                          SizedBox(width: 1.sp),
                          Icon(Icons.star_rate_rounded, color: AppColors.yellow, size: 14.sp),
                          Text(
                            item.rating ?? "0.0",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: context.theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        formatISTTime(item.startTime.toString()),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: context.theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.sp),
                // Status + paid + favourite column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StatusPill(
                      status: getStatus(item.rideStatus),
                      color: getStatusColor(item.rideStatus),
                    ),
                    SizedBox(height: 6.sp),
                    if (item.isPaid == true)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5.sp,
                            height: 5.sp,
                            decoration: BoxDecoration(
                              color: AppColors.green19,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.sp),
                          Text(
                            "Paid",
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.green19,
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: 6.sp),
                    if (item.driverId?.isNotEmpty ?? false)
                      FavouriteButton(item: item, controller: controller),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, color: context.theme.dividerColor),

          // ── Stat chips ──────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 12.sp),
            child: Row(
              children: [
                Expanded(
                  child: _StatChip(
                    icon: Icons.location_on_sharp,
                    label: "Distance",
                    value: "${item.distance ?? '0'} km",
                  ),
                ),
                SizedBox(width: 8.sp),
                Expanded(
                  child: _StatChip(
                    icon: Icons.access_time_filled_outlined,
                    label: "Duration",
                    value: AppConstants.formatSecondsToHrAndMin(item.duration ?? 0),
                  ),
                ),
                SizedBox(width: 8.sp),
                Expanded(
                  child: _StatChip(
                    icon: Icons.account_balance_wallet_rounded,
                    label: "Total",
                    value: "₹${item.total ?? '0'}",
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: context.theme.dividerColor),

          // ── Fare breakdown ──────────────────────────────────────
          if ((double.tryParse(item.referralDiscount ?? '0') ?? 0) > 0)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
              child: Column(
                children: [
                  _FareRow(label: "Base fare", value: "₹${item.fare ?? '0'}"),
                  _FareRow(
                    label: "Referral discount",
                    value: "− ₹${item.referralDiscount}",
                    valueColor: AppColors.green19,
                  ),
                  SizedBox(height: 8.sp),
                  Divider(height: 1, color: context.theme.dividerColor),
                  SizedBox(height: 8.sp),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total paid",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: context.theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      Text(
                        "₹${item.total ?? item.fare ?? '0'}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          color: context.theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          Divider(height: 1, color: context.theme.dividerColor),

          // ── Route ───────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.all(16.sp),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.sp),
                border: Border.all(color: context.theme.dividerColor, width: 0.5),
              ),
              child: IntrinsicHeight(
                // key: lets CustomPaint match the text column height
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 16.sp),
                      child: CustomPaint(
                        size: Size(10.sp, double.infinity),
                        painter: _RouteLinePainter(),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 14.sp, right: 12.sp, bottom: 12.sp),
                            child: Text(
                              item.startLocation ?? "",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13.sp),
                            ),
                          ),
                          Divider(height: 1, color: context.theme.dividerColor),
                          Padding(
                            padding: EdgeInsets.only(top: 12.sp, right: 12.sp, bottom: 14.sp),
                            child: Text(
                              item.endLocation ?? "",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13.sp),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Divider(height: 1, color: context.theme.dividerColor),

          // ── Action buttons ──────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 12.sp),
                  child: _ActionButton(
                    icon: Icons.near_me_outlined,
                    label: "View route",
                    onTap: () => controller.launchGoogleMapsRoute(
                      startLat: item.startLocationLat ?? "0",
                      startLng: item.startLocationLong ?? "0",
                      endLat: item.endLocationLat ?? "0",
                      endLng: item.endLocationLong ?? "0",
                    ),
                  ),
                ),
              ),
              // Expanded(
              //   child: Padding(
              //     padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 12.sp),
              //     child: _ActionButton(
              //       icon: Icons.receipt_long,
              //       label: "Receipt",
              //       onTap: () => openPdfViewer(item),
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  String getStatus(String? rideStatus) {
    switch (rideStatus) {
      case "RED" || "FRED":
        return "Requested";
      case "ACD":
        return "Accepted";
      case "CAD" || "FCAD":
        return "Cancelled";
      case "ONG":
        return "Ongoing";
      case "COD":
        return "Completed";
      case "PSD":
        return "Paused";
      case "RSD":
        return "Resumed";
      case "RDP":
        return "Reached Pickup";
      case "RDF":
        return "Reached Drop-off";
      case "PID":
        return "Payment Initiated";
      case "PCD":
        return "Payment Completed";
      default:
        return "Not Available";
    }
  }

  Color getStatusColor(String? rideStatus) {
    switch (rideStatus) {
      case "COD":
        return AppColors.green19;
      case "CAD" || "FCAD":
        return AppColors.red;
      default:
        return Colors.orangeAccent;
    }
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────
// IMPORTANT: No sub-widget accepts BuildContext as a constructor parameter.
// Each widget uses the context from its own build(BuildContext context) method.
// Storing a parent's BuildContext in a child widget's field causes the
// semantics assertion: '!semantics.parentDataDirty' is not true.

class _TypePill extends StatelessWidget {
  final String label;

  const _TypePill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 3.sp),
      decoration: BoxDecoration(
        color: context.theme.dividerColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: context.theme.textTheme.bodySmall?.color,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusPill({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 3.sp),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.sp,
            height: 5.sp,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 4.sp),
          Text(
            status,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 10.sp),
      decoration: BoxDecoration(
        color: context.theme.dividerColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: context.theme.textTheme.bodySmall?.color?.withOpacity(0.6),
            ),
          ),
          SizedBox(height: 3.sp),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: context.theme.textTheme.bodyLarge?.color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _FareRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: context.theme.textTheme.bodySmall?.color,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: valueColor ?? context.theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 11.sp),
        decoration: BoxDecoration(
          border: Border.all(color: context.theme.dividerColor, width: 0.5),
          borderRadius: BorderRadius.circular(10.sp),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.sp, color: context.theme.textTheme.bodySmall?.color),
            SizedBox(width: 6.sp),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: context.theme.textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavouriteButton extends StatelessWidget {
  final Result item;
  final MyRidesController controller;

  const FavouriteButton({
    required this.item,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return GestureDetector(
        onTap: () => controller.addAndRemoveFavorite(item, item.isFavDriver?.value ?? false),
        child: Container(
          height: 28.sp,
          width: 28.sp,
          decoration: BoxDecoration(
            color: AppColors.yellow230,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: (item.isFaveIconLoading?.value ?? false)
                ? CupertinoActivityIndicator(color: AppColors.black, radius: 7.sp)
                : Icon(
                    (item.isFavDriver?.value ?? false) ? Icons.favorite : Icons.favorite_border,
                    size: 15.sp,
                    color: AppColors.black,
                  ),
          ),
        ),
      );
    });
  }
}

class _RouteLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;

    // Top dot (green circle, hollow)
    final Paint greenStroke = Paint()
      ..color = AppColors.green19
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(cx, 5), 5, greenStroke);

    // Connector line
    final Paint linePaint = Paint()
      ..color = Colors.grey.withOpacity(0.4)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(cx, 13),
      Offset(cx, size.height - 13),
      linePaint,
    );

    // Bottom dot (red filled)
    final Paint redFill = Paint()
      ..color = AppColors.red
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, size.height - 5), 5, redFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
