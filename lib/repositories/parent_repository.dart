import 'package:my_flutter_app/models/child_model.dart';
import 'package:my_flutter_app/models/user_model.dart';
import 'package:my_flutter_app/services/api_service.dart';

class ParentRepository {
  Future<UserModel> getParentProfile(String parentId, String token) async {
    final json = await ApiService.getParentProfile(parentId, token);
    return UserModel.fromJson(json);
  }

  Future<List<ChildModel>> getChildren(String parentId, String token) async {
    final list = await ApiService.getParentChildren(parentId, token);
    return list.map((e) => ChildModel.fromJson(e)).toList();
  }

  Future<UserModel> updateParentProfile({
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
    telephone: phone, 
    );
    return UserModel.fromJson(json);
  }
}
