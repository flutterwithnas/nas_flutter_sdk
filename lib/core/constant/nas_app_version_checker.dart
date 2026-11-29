import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class NasAppVersionDetails extends StatelessWidget {
  const NasAppVersionDetails({super.key, this.fontColor = Colors.blueGrey, this.fontSize = 8});

  final Color fontColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final packageInfo = snapshot.data;
        final currentVersionCode = packageInfo?.version ?? '';
        final currentBuildNo = packageInfo?.buildNumber ?? '';

        if (currentVersionCode.isEmpty && currentBuildNo.isEmpty) {
          return const SizedBox.shrink();
        }

        return Text(
          '$currentVersionCode.$currentBuildNo',
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: fontColor),
        );
      },
    );
  }
}
