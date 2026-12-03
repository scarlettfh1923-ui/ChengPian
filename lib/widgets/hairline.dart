import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: indent),
      height: 1,
      color: AppColors.hairline,
    );
  }
}
