import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/design/tokens/app_colors.dart';

/// Per-user accent + glyph, shared by transaction rows, wishlist and settings.
Color userColor(UserName user) =>
    user == UserName.noval ? AppColors.noval : AppColors.kharinUser;

IconData userIcon(UserName user) =>
    user == UserName.noval ? CupertinoIcons.person : CupertinoIcons.heart_fill;
