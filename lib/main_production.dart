import 'package:game_black/app/app.dart';
import 'package:game_black/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
