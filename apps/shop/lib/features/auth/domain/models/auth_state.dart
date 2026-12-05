import 'package:homeplus_express/features/auth/domain/models/member_model.dart';

/// guest = browsing without login; needsJoin = logged in but not a member of this shop yet.
enum AuthStatus { guest, needsJoin, member }

class AuthState {
  final AuthStatus status;
  final MemberModel? member;

  /// From the ID token (`name` / `preferred_username` / `email`); the member DTO has no name.
  final String? displayName;

  const AuthState(this.status, {this.member, this.displayName});
  const AuthState.guest() : this(AuthStatus.guest);
}
