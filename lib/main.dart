import 'package:study/app_runner.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/build_type.dart';
import 'package:study/config/env.dart';
import 'package:study/config/environment.dart';

Future<void> main(List<String> args) async {
  final buildType = switch (Env.name) {
    'prod' => BuildType.release,
    'qa' => BuildType.qa,
    _ => BuildType.debug,
  };

  Environment.init(buildType: buildType, config: const AppConfig());
  await run();
}
