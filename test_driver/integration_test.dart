// Standard driver so integration tests can run with `flutter drive`:
// flutter drive --driver=test_driver/integration_test.dart --target=integration_test/<file>.dart -d <device>
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
