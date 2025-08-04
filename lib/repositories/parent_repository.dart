import 'package:my_flutter_app/constants.dart';
import 'package:my_flutter_app/models/child_model.dart';
import 'package:my_flutter_app/models/user_model.dart';
import 'package:my_flutter_app/services/api_service.dart';

class ParentRepository {
  Future<ParentModel> getParentProfile(String parentId, String token) async {
    final json = await ApiService.getParentProfile(parentId, token);
    return ParentModel.fromJson(json);
  }

  Future<List<ChildModel>> getChildren(String token) async {
    final list = await ApiService.getParentChildren(token);
    return list.map((e) => ChildModel.fromJson(e)).toList();
  }

  Future<ParentModel> updateParentProfile({
    required String parentId,
    required String token,
    required String name,
    required String email,
    required String phone,
  }) async {
    final json = await ApiService.updateParentProfile(
      parentId: parentId,
      token: token,
      name: name,
      email: email,
      phone: phone,
    );
    return ParentModel.fromJson(json);
  }
}
