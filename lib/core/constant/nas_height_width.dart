import 'package:material_ui/material_ui.dart';

double nasHeight(BuildContext context) {
  return MediaQuery.of(context).size.height;
}

double nasWidth(BuildContext context) {
  return MediaQuery.of(context).size.width;
}

Widget nasHeight2() => const SizedBox(height: 2);
Widget nasHeight5() => const SizedBox(height: 5);
Widget nasHeight6() => const SizedBox(height: 6);
Widget nasHeight8() => const SizedBox(height: 8);
Widget nasHeight10() => const SizedBox(height: 10);
Widget nasHeight12() => const SizedBox(height: 12);
Widget nasHeight14() => const SizedBox(height: 14);
Widget nasHeight15() => const SizedBox(height: 15);
Widget nasHeight16() => const SizedBox(height: 16);
Widget nasHeight18() => const SizedBox(height: 18);
Widget nasHeight20() => const SizedBox(height: 20);
Widget nasHeight22() => const SizedBox(height: 22);
Widget nasHeight24() => const SizedBox(height: 24);
Widget nasHeight25() => const SizedBox(height: 25);
Widget nasHeight30() => const SizedBox(height: 30);
Widget nasHeight40() => const SizedBox(height: 40);
Widget nasHeight50() => const SizedBox(height: 50);
Widget nasHeight55() => const SizedBox(height: 55);
Widget nasHeight60() => const SizedBox(height: 60);

Widget nasWidth2() => const SizedBox(width: 2);
Widget nasWidth5() => const SizedBox(width: 5);
Widget nasWidth10() => const SizedBox(width: 10);
Widget nasWidth12() => const SizedBox(width: 12);
Widget nasWidth14() => const SizedBox(width: 14);
Widget nasWidth15() => const SizedBox(width: 15);
Widget nasWidth16() => const SizedBox(width: 16);
Widget nasWidth18() => const SizedBox(width: 18);
Widget nasWidth20() => const SizedBox(width: 20);
Widget nasWidth25() => const SizedBox(width: 25);
Widget nasWidth30() => const SizedBox(width: 30);
Widget nasWidth35() => const SizedBox(width: 35);
Widget nasWidth40() => const SizedBox(width: 40);
Widget nasWidth50() => const SizedBox(width: 50);

Widget nasKeyboardPadding(BuildContext context) =>
    Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom));

double nasSizeByHeight(BuildContext context, double size) {
  return MediaQuery.of(context).size.height * size;
}

double nasSizeByWidth(BuildContext context, double size) {
  return MediaQuery.of(context).size.width * size;
}
