/// Core widgets exports for the FitPro app.
/// 
/// Import this file to access all reusable widgets:
/// ```dart
/// import 'package:fitpro/core/widgets/widgets.dart';
/// ```

export 'custom_button.dart';
export 'custom_text_field.dart';
export 'empty_state_widget.dart';
export 'error_state_widget.dart';
export 'gradient_card.dart';
export 'ios_widgets.dart';
export 'loading_widget.dart';
export 'responsive_builder.dart';
export 'shimmer_loader.dart';
export 'stat_card.dart';

// Adaptive widgets (platform-aware)
export 'adaptive_button.dart';
export 'adaptive_text_field.dart' hide isIOS;
export 'adaptive_controls.dart' hide isIOS;
export 'adaptive_containers.dart' hide isIOS;
