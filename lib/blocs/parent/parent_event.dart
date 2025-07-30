abstract class ParentEvent {}

class LoadParentData extends ParentEvent {
  final String parentId;
  final String token;

  LoadParentData(this.parentId, this.token);
}

class UpdateParentEvent extends ParentEvent {
  final String parentId;
  final String token;
  final String name;
  final String email;
  final String phone;

  UpdateParentEvent({
    required this.parentId,
    required this.token,
    required this.name,
    required this.email,
    required this.phone,
  });
}
