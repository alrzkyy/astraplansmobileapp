enum UserRole {
  student,
  expert,
  owner;

  String get displayName => name[0].toUpperCase() + name.substring(1);

  bool get isOwner => this == UserRole.owner;
  bool get isExpert => this == UserRole.expert;
  bool get isAdmin =>
      this == UserRole.owner; // For backward compatibility if used
}
