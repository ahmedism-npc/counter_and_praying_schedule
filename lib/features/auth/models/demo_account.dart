enum DemoAccount {
  user('User', 'mahasiswa@itbs.ac.id', 'Mahasiswa ITBS'),
  admin('Admin', 'ahmad.fathoni@itbs.ac.id', 'Ahmad Fathoni');

  const DemoAccount(this.roleLabel, this.email, this.displayName);

  static const password = '123456';

  final String roleLabel;
  final String email;
  final String displayName;
}
