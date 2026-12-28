/// Application roles driving role-based access control (RBAC).
enum UserRole {
  guest,
  member,
  admin;

  String get label => switch (this) {
        UserRole.guest => 'Guest',
        UserRole.member => 'Member',
        UserRole.admin => 'Admin',
      };

  String get description => switch (this) {
        UserRole.guest => 'Read-only preview access without saving edits.',
        UserRole.member => 'Can manage their profile and create workspace items.',
        UserRole.admin =>
          'Full workspace access including deleting items and managing roles.',
      };

  bool get canCreateItems => this == UserRole.member || this == UserRole.admin;
  bool get canDeleteItems => this == UserRole.admin;
  bool get canManageRoles => this == UserRole.admin;
  bool get canEditProfile => this == UserRole.member || this == UserRole.admin;
}
