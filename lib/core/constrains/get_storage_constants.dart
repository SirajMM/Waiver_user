class BoxKeys {
  static String userType = "userType";
  static String darkMode = "darkMode";
  static String userTypeCode = "userTypeCode";
  static String token = "token";
  static String registerToken = "token";
  static String userName = "userName";
  static String userID = "userID";
  static String userImage = "userImage";
  static String deviceId = "deviceId";
  static String baseUrl = "baseUrl";
  static String baseUrlImage = "baseUrlImage";
  static String rideId = "rideId";
  static String driverId = "driverId";
  static String paymentMethod = "paymentMethod";
  static String paymentType = "paymentType";
  static String lastLocation = "lastLocation";
}

enum ShowTimerState { timer, text, loading }

class UserType {
  static String chauffeur = "chauffeur";
  static String fleet = "fleet";
  static String driver = "driver";
}

class UserTypeCode {
  static String customer = "CTR";
}

class DocumentType {
  static String aadhar = "ADR";
  static String license = "LCS";
  static String policeClearanceCertificate = "CLS";
}

class NotificationType {
  static String payment = "PYT";
  static String cashBack = "CBT";
  static String discount = "DST";
}

class EarningType {
  static String payment = "RFE";
  static String ride = "ITE";
}

class DriverTypes {
  static const String driver = "DVR";
  static const String chauffeur = "CHR";
}

class TripMode {
  static const String roundTrip = "RND";
  static const String oneWayTrip = "ONE";
}

enum PassengerState {
  idle,
  loading,
  waitingForDriver,
  driverArrived,
  goingToDestination,
  reachedDestination,
  makingPayment,
  review
}
