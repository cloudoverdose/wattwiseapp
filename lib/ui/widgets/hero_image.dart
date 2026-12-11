import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class HeroImage extends StatelessWidget {
  static const double _minScreenHeight = 640.0;
  static const double _imageHeight = 200.0;

  final bool hidden;

  const HeroImage({
    super.key,
    this.hidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = hidden || MediaQuery.viewInsetsOf(context).bottom > 0;
    final shortScreen = MediaQuery.sizeOf(context).height < _minScreenHeight;
    if (keyboardOpen || shortScreen) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: wattSpaceLg),
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(wattRadiusLg),
          child: Image.asset(
            'assets/images/hero_login.png',
            height: _imageHeight,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
