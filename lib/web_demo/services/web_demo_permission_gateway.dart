import 'package:akar/features/permissions/domain/entities/app_permission_type.dart';
import 'package:akar/features/permissions/domain/entities/permission_step_status.dart';
import 'package:akar/features/permissions/domain/services/permission_gateway.dart';

/// Web demo permission gateway that bypasses OS permission prompts and
/// treats all required permissions as granted.
class WebDemoPermissionGateway implements PermissionGateway {
  @override
  Future<PermissionStepStatus> checkStatus(AppPermissionType type) async {
    return PermissionStepStatus.granted;
  }

  @override
  Future<PermissionStepStatus> request(AppPermissionType type) async {
    return PermissionStepStatus.granted;
  }

  @override
  Future<bool> openSettings() async => true;
}
