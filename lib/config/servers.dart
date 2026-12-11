class XtreamServerConfig {
  final String name;
  final String host;
  final String username;
  final String password;

  const XtreamServerConfig({
    required this.name,
    required this.host,
    required this.username,
    required this.password,
  });
}

const List<XtreamServerConfig> kConfiguredServers = [
  XtreamServerConfig(
    name: 'Server 1 (I-G8)',
    host: 'http://s2.i-g8.com:2095',
    username: 'ahmedxsamirx15',
    password: 'ma6936f',
  ),
  XtreamServerConfig(
    name: 'Server 2 (TVTop 4K)',
    host: 'http://tvtop4k.pro:80',
    username: '5442106844',
    password: '7330328527',
  ),
  XtreamServerConfig(
    name: 'Server 3 (RoomyTV)',
    host: 'http://roomytv.xyz:80',
    username: '4K35H2N',
    password: '1PUQ5U8',
  ),
  XtreamServerConfig(
    name: 'Server 4 (AdMagnum)',
    host: 'http://admagnum.net:80',
    username: '94W4R5E',
    password: '7996782',
  ),
];
