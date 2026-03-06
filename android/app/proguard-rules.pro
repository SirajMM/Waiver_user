-keepattributes *Annotation*

-keep class * implements android.os.Parcelable { *; }
-keep class com.google.firebase.messaging.RemoteMessage { *; }
-keep class com.google.firebase.messaging.RemoteMessage$Notification { *; }
-keepclassmembers class io.flutter.embedding.engine.FlutterJNI { *; }
-keepclassmembers class io.flutter.embedding.engine.dart.DartExecutor { *; }
-keep class com.google.common.reflect.TypeToken
-keep class * extends com.google.common.reflect.TypeToken
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-optimizations !method/inlining/
-keepclasseswithmembers class * {
  public void onPayment*(...);
}

# Fix for R8 missing classes (Guava/J2ObjC)
-dontwarn com.google.j2objc.annotations.RetainedWith
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn org.checkerframework.**
