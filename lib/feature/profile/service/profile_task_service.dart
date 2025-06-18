import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileTaskServiceProvider = Provider.autoDispose<ProfileTaskService>((ref) {
  return ProfileTaskService(ref: ref);
});

class ProfileTaskService {
  final Ref ref;
  ProfileTaskService({required this.ref});


}
