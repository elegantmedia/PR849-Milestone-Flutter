import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/auth/auth.dart';

class MoreController extends ChangeNotifier {
  MoreController();

  final AuthService _authService = GetIt.instance<AuthService>();

  Future<void> logout(BuildContext context) async {
    await _authService.logout();
  }
}
